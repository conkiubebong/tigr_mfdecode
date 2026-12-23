# Decoding H.264

```tigr
from mf_h264 import MfDecoder, MfFrame, mf_h264_open, MF_PUSH_OK, MF_PULL_FRAME, MF_PULL_NEED_INPUT

def decode_one(decoder: MfDecoder, access_unit: list[int]) -> None:
    if not decoder.ok:
        print(decoder.err)
        return
    if decoder.push(access_unit, 0) != MF_PUSH_OK:
        print(decoder.err)
        return
    frame = MfFrame()
    status = decoder.pull(frame)
    if status == MF_PULL_NEED_INPUT:
        decoder.drain()                   # end of stream: release held pictures
        status = decoder.pull(frame)
    if status == MF_PULL_FRAME:
        print(str(frame.width) + "x" + str(frame.height))
    else:
        print("no frame: " + decoder.err)

def main() -> None:
    # One 64x64 grey picture: Annex B SPS, PPS and an IDR slice.
    access_unit: list[int] = [
        0, 0, 0, 1, 103, 66, 192, 30, 218, 16, 153,
        0, 0, 0, 1, 104, 206, 60, 128,
        0, 0, 0, 1, 101, 184, 74,
        39, 39, 39, 39, 39, 39, 39, 39, 39, 39, 39, 39, 39, 39, 39, 39, 128,
    ]
    decoder = mf_h264_open(64, 64, True)
    try:
        decode_one(decoder, access_unit)
    finally:
        decoder.close()

main()
```

## Opening

`mf_h264_open(w, h, low_latency)` returns an `MfDecoder`. `w` and `h` are the picture size from the SPS when you know it; pass 0 to let the decoder find it (a format change follows, which `pull` handles itself).

On failure `ok` is `False`, and `err` and `hr` say which call failed. Call `close()` in both cases to release what was acquired.

`mf_h264_open_into(dec, w, h, low_latency)` does the same for a fresh `MfDecoder` that you supply.

## Pushing and pulling

- `push(au, pts)` queues one complete access unit (Annex B, with start codes) given as a `list[int]` of bytes. `push_range(au, start, end, pts)` queues the half-open range `au[start:end]`.
- `pts` is in units of 100 ns and comes back in `MfFrame.pts`.
- `pull(frame)` fills one picture into `frame`. Reuse the same `MfFrame` for the whole stream.

| Value | Returned by | Meaning |
|---|---|---|
| `MF_PUSH_OK` (0) | `push` | the unit was queued |
| `MF_PUSH_NOT_ACCEPTING` (1) | `push` | pull until `MF_PULL_NEED_INPUT`, then push the same unit again |
| `MF_PULL_NEED_INPUT` (0) | `pull` | nothing more until the next push, or the drain has finished |
| `MF_PULL_FRAME` (1) | `pull` | `frame` was filled |
| negative | `push`, `pull`, `drain`, `flush` | a failure: the HRESULT (see `err`), or -1 when the decoder is not open |

## End of stream, seeking and closing

- `drain()` signals end of stream. Then call `pull` until it returns `MF_PULL_NEED_INPUT`.
- `flush()` discards queued input and output. Resume with a keyframe.
- `close()` releases every COM object and allocation once. A second call does nothing.

COM is initialised on the calling thread, so open, use and close a decoder on the same thread.

## Opening many decoders

`mf_runtime_start()` initialises COM and starts Media Foundation and returns 0 or the first failing HRESULT. Pair each success with `mf_runtime_stop()` on the same thread. It is optional: `mf_h264_open` and `close` start and stop both themselves. The source comment records that on Windows 10 build 19045 each full teardown and restart cost about 39 KB of private memory inside the OS, which holding the runtime open avoids.

## API

Import these from `mf_h264`. `MfDecoder`, `MfFrame` and `mf_h264_open` are also in `mfdecode`.

| Name | Behaviour |
|---|---|
| `mf_h264_open(w: int, h: int, low_latency: bool) -> MfDecoder` | create a configured decoder |
| `mf_h264_open_into(dec: MfDecoder, w: int, h: int, low_latency: bool) -> None` | configure a supplied decoder |
| `mf_runtime_start() -> int`, `mf_runtime_stop() -> None` | hold COM and Media Foundation open |
| `MfDecoder.push(au: list[int], pts: int) -> int` | queue a whole list as one access unit |
| `MfDecoder.push_range(d: list[int], start: int, end: int, pts: int) -> int` | queue part of a list |
| `MfDecoder.pull(f: MfFrame) -> int` | fetch one picture |
| `MfDecoder.drain() -> int`, `MfDecoder.flush() -> int` | end or discard the stream |
| `MfDecoder.close() -> None` | release everything |

Useful `MfDecoder` fields: `ok`, `err`, `hr`, `low_latency` (whether the low-latency attribute was accepted), `stream_changes`, `inputs`, `frames_out`.

### Internals

These are public but normally only used by the decoder itself.

| Name | Behaviour |
|---|---|
| `MfDecoder.g(index: int) -> int` | address of an entry in the GUID table |
| `MfDecoder.fail(what: str, hr: int) -> int` | record a failure and return `hr` |
| `MfDecoder.set_input_type(w: int, h: int) -> int` | configure the H.264 input type |
| `MfDecoder.set_output_nv12() -> int` | select the NV12 output type |
| `MfDecoder.read_u32_attr(obj: int, gi: int, dflt: int) -> int` | read a UINT32 attribute or return the default |
| `MfDecoder.read_output_format() -> int` | read size, stride, crop and colour metadata |
| `MfDecoder.make_out_sample() -> int`, `MfDecoder.release_out_sample() -> None` | manage the reusable output sample |
| `MfDecoder.message(msg: int, param: int) -> int` | send a transform message |
| `MfDecoder.read_sample(smp: int, f: MfFrame) -> int` | copy an output sample into a frame |
| `mf_guid_table() -> int` | allocate the GUID table; the caller owns it |
| `MFCreateMediaType(out: int) -> i32`, `MFCreateSample(out: int) -> i32`, `MFCreateMemoryBuffer(max_length: u32, out: int) -> i32` | the Windows calls in `mfplat.dll` |

`mf_h264` also exposes the constants used by those internals: the vtable slots (`T_*`, `A_*`, `S_*`, `B_*`), the `MFT_MESSAGE_*` and `MFT_OUTPUT_STREAM_*` values and the GUID table indexes (`G_*`). Their values are in [`mfdecode/decode/mf_h264.tg`](../decode/mf_h264.tg).

## Decoding on the graphics card (`mf_d3d11`)

`mf_gpu_open()` returns an `MfGpu` (`ok`, `err`, `manager`). Pass `manager` to
`mf_h264_open_into(..., manager)` to decode on the card (`MfDecoder.hardware`).
Frames arrive in system memory as with CPU decoding. Close every decoder before
`MfGpu.close()`. Older cards can be slower per picture than the CPU; measure.

## Many streams at once (`mf_batch`)

`MfBatch` decodes, and optionally converts, many CPU streams on several threads:
`clear()`, then per stream `begin(dec, frame)`, `unit(bytes, pts)`,
`output(job, address)`; `run(threads)`; read `pictures(job)` and `status(job)`.
`begin` refuses a stream that has no picture yet; decode it with push/pull. A
negative status usually means the picture size changed: the output format is
already agreed on, so flush and start again from a keyframe with push/pull.
Needs a compiled program (`daomai build`), not `daomai run`.