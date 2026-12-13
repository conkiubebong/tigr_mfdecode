# tigr-mfdecode

Windows Media Foundation H.264 decoder bindings and NV12 frame conversion for native Windows x64 programs.

## Capabilities

Install with `daomai install tigr-mfdecode`. Imports: `mfdecode`, `mf_com`, `mf_h264`, `mf_nv12`. No external Tigr packages. Uses the Windows Media Foundation H.264 transform, COM, `mem` and `fs`. See the [consumer example](#install-and-import).

| Task | Public API | Source owner |
| --- | --- | --- |
| Initialize COM and Media Foundation and work with HRESULTs and GUIDs | `com_init`, `mf_startup`, `hr_name`, `guid_pack` | `mfdecode/interop/mf_com.tg` |
| Open the Media Foundation decoder and push, pull, drain or flush frames | `mf_h264_open`, `MfDecoder`, `MfFrame` | `mfdecode/decode/mf_h264.tg` |
| Convert cropped NV12 frames to I420 or ARGB | `mf_nv12_append_i420`, `mf_nv12_to_argb` | `mfdecode/pixels/mf_nv12.tg` |

The native consumer target is Windows x64. Feed complete H.264 access units and pull NV12 frames. Keep COM startup and cleanup on the same thread.

## Install and import

Run `daomai install tigr-mfdecode` in your project. The package exposes `mf_com`, `mf_h264` and `mf_nv12`. It uses built-in `mem` and `fs` modules and Windows system libraries. The decoder requires the H.264 Media Foundation transform on the host.

```tigr
from mf_com import hr_name
from mf_nv12 import MF_BT709, mf_yuv_coef

coef = mf_yuv_coef(MF_BT709, False)
assert coef.y_off == 16
print(hr_name(0))
```

Save as `app.tg`, build with `daomai build app.tg --release -o app.exe`, then run `app.exe`. To decode, open a decoder with `mf_h264_open`, check `ok`, push complete H.264 access units with timestamps in 100 ns units, and pull into a reusable `MfFrame`. Call `close()` even after a failed open to release partially acquired resources. Pair every successful `mf_runtime_start()` with `mf_runtime_stop()`.

## Licenses

- [LICENSE-MIT](LICENSE-MIT)
- [LICENSE-APACHE](LICENSE-APACHE)
## Source layout

The main package is `mfdecode`. Use `from mfdecode import MfDecoder` for the package entry point. The function groups live in `mfdecode/interop/`, `mfdecode/decode/`, `mfdecode/pixels/`. The ZIP also exposes the existing import names through the entry files at the repository root. When building directly from a checkout, include the repo root in the search paths.

## API reference

| Import | API | Behavior |
| --- | --- | --- |
| `mf_com` | `com_init`, `com_uninit`, `com_create`, `mf_startup`, `mf_shutdown` | Wrap initialization, COM object creation and Media Foundation runtime shutdown. The uppercase wrappers below expose the corresponding Windows calls directly. |
| `mf_com` | `com_method`, `com_addref`, `com_release`, `com_qi` | Resolve a vtable slot, retain or release an owned reference, or query an interface. Pass valid COM pointers and correctly sized output buffers. |
| `mf_com` | `com_x_ul`, `com_*_hr`, `com_call_*` | Call a typed COM method using a function pointer or object and vtable slot. The suffix encodes the ABI argument types and result. |
| `mf_com` | `hr_failed`, `hr_hex`, `hr_name`, `ComResult` | Test, format and describe HRESULTs. `ComResult.ok()` reports success and `message()` describes the operation and status. |
| `mf_com` | `guid_write`, `guid_pack`, `guid_equal`, `guid_text` | Write, pack, compare or display GUIDs using caller-owned storage. |
| `mf_h264` | `MFCreateMediaType`, `MFCreateSample`, `MFCreateMemoryBuffer`, `mf_guid_table` | Allocate native media objects or build the decoder's native GUID table. |
| `mf_h264` | `mf_runtime_start`, `mf_runtime_stop`, `mf_h264_open`, `mf_h264_open_into` | Start or stop the shared runtime, create a configured decoder or initialize a caller-supplied decoder. |
| `mf_h264` | `MfDecoder.push`, `push_range`, `pull`, `drain`, `flush`, `close` | Feed an access unit, receive one frame or a need-input result, drain or discard queued work, and release the decoder. Check the returned status and decoder error fields. |
| `mf_h264` | `MfFrame`, `MfFrame.store`, `mf_frame_store` | Hold NV12 bytes, visible crop, coded dimensions, stride, timestamp and color metadata. The store helpers copy a native byte range. |
| `mf_h264` | `MfDecoder.g`, `fail`, `set_input_type`, `set_output_nv12`, `read_u32_attr`, `read_output_format`, `make_out_sample`, `release_out_sample`, `message`, `read_sample` | Access decoder internals for GUID lookup, error handling, format negotiation, sample lifetime and transform messages. |
| `mf_nv12` | `MfYuvCoef`, `MF_BT601`, `MF_BT709`, `mf_yuv_coef`, `mf_fix`, `mf_clamp255` | Select color conversion coefficients, round to fixed point and clamp channel values. |
| `mf_nv12` | `mf_nv12_planes`, `mf_nv12_append_i420`, `mf_nv12_to_argb` | Append cropped Y/U/V planes, planar I420 bytes or packed ARGB pixels to caller-owned lists. |
| `mf_nv12` | `mf_ppm_bytes`, `mf_ppm_write` | Encode packed pixel data as PPM bytes or write a PPM file. |

Use `from mf_com import <name>`, `from mf_h264 import <name>` or `from mf_nv12 import <name>` for top-level functions and types. Call a `Class.method` on an instance. COM initialization and matching cleanup run on the same thread. Use `MF_PUSH_NOT_ACCEPTING` to decide when to pull before retrying a push. `MF_PULL_FRAME` means the output frame is ready. `MF_PULL_NEED_INPUT` means there is no more output for the current input.

### `mf_com`

- `CoInitializeEx(reserved: int, flags: u32) -> i32` — Initialize COM on the calling thread with caller-supplied flags.
- `CoUninitialize() -> None` — Balance a successful COM initialization on the calling thread.
- `CoCreateInstance(clsid: int, outer: int, clsctx: u32, iid: int, out: int) -> i32` — Create a COM object with the supplied class, context and interface identifiers.
- `MFStartup(version: u32, flags: u32) -> i32` — Start Media Foundation with the supplied version and flags.
- `MFShutdown() -> i32` — Balance a successful Media Foundation startup.
- `com_x_ul(code: int, this: int) -> u32` — Call a COM function pointer with no extra arguments and return an unsigned reference count.
- `com_x_hr(code: int, this: int) -> i32` — Call a COM function pointer with no extra arguments and return its HRESULT.
- `com_p_hr(code: int, this: int, a: int) -> i32` — Call a COM function pointer with pointer arguments and return its HRESULT.
- `com_pp_hr(code: int, this: int, a: int, b: int) -> i32` — Call a COM function pointer with pointer, pointer arguments and return its HRESULT.
- `com_ppp_hr(code: int, this: int, a: int, b: int, c: int) -> i32` — Call a COM function pointer with pointer, pointer, pointer arguments and return its HRESULT.
- `com_u_hr(code: int, this: int, a: u32) -> i32` — Call a COM function pointer with unsigned 32-bit integer arguments and return its HRESULT.
- `com_up_hr(code: int, this: int, a: u32, b: int) -> i32` — Call a COM function pointer with unsigned 32-bit integer, pointer arguments and return its HRESULT.
- `com_uup_hr(code: int, this: int, a: u32, b: u32, c: int) -> i32` — Call a COM function pointer with unsigned 32-bit integer, unsigned 32-bit integer, pointer arguments and return its HRESULT.
- `com_upu_hr(code: int, this: int, a: u32, b: int, c: u32) -> i32` — Call a COM function pointer with unsigned 32-bit integer, pointer, unsigned 32-bit integer arguments and return its HRESULT.
- `com_pu_hr(code: int, this: int, a: int, b: u32) -> i32` — Call a COM function pointer with pointer, unsigned 32-bit integer arguments and return its HRESULT.
- `com_pq_hr(code: int, this: int, a: int, b: i64) -> i32` — Call a COM function pointer with pointer, signed 64-bit integer arguments and return its HRESULT.
- `com_q_hr(code: int, this: int, a: i64) -> i32` — Call a COM function pointer with signed 64-bit integer arguments and return its HRESULT.
- `com_uupp_hr(code: int, this: int, a: u32, b: u32, c: int, d: int) -> i32` — Call a COM function pointer with unsigned 32-bit integer, unsigned 32-bit integer, pointer, pointer arguments and return its HRESULT.
- `com_ppup_hr(code: int, this: int, a: int, b: int, c: u32, d: int) -> i32` — Call a COM function pointer with pointer, pointer, unsigned 32-bit integer, pointer arguments and return its HRESULT.
- `com_method(obj: int, slot: int) -> int` — Read the native code pointer from the requested COM vtable slot.
- `com_addref(obj: int) -> int` — Retain one reference and return the new reference count.
- `com_release(obj: int) -> int` — Release one reference and return the remaining count. A null pointer is accepted.
- `com_qi(obj: int, iid: int, out: int) -> int` — Request an interface by IID and write the result to the supplied pointer slot.
- `com_call_x(obj: int, slot: int) -> int` — Invoke the vtable slot using the `com_x_hr` calling signature and return its HRESULT.
- `com_call_p(obj: int, slot: int, a: int) -> int` — Invoke the vtable slot using the `com_p_hr` calling signature and return its HRESULT.
- `com_call_pp(obj: int, slot: int, a: int, b: int) -> int` — Invoke the vtable slot using the `com_pp_hr` calling signature and return its HRESULT.
- `com_call_ppp(obj: int, slot: int, a: int, b: int, c: int) -> int` — Invoke the vtable slot using the `com_ppp_hr` calling signature and return its HRESULT.
- `com_call_u(obj: int, slot: int, a: int) -> int` — Invoke the vtable slot using the `com_u_hr` calling signature and return its HRESULT.
- `com_call_up(obj: int, slot: int, a: int, b: int) -> int` — Invoke the vtable slot using the `com_up_hr` calling signature and return its HRESULT.
- `com_call_uup(obj: int, slot: int, a: int, b: int, c: int) -> int` — Invoke the vtable slot using the `com_uup_hr` calling signature and return its HRESULT.
- `com_call_upu(obj: int, slot: int, a: int, b: int, c: int) -> int` — Invoke the vtable slot using the `com_upu_hr` calling signature and return its HRESULT.
- `com_call_pu(obj: int, slot: int, a: int, b: int) -> int` — Invoke the vtable slot using the `com_pu_hr` calling signature and return its HRESULT.
- `com_call_pq(obj: int, slot: int, a: int, b: int) -> int` — Invoke the vtable slot using the `com_pq_hr` calling signature and return its HRESULT.
- `com_call_q(obj: int, slot: int, a: int) -> int` — Invoke the vtable slot using the `com_q_hr` calling signature and return its HRESULT.
- `com_call_uupp(obj: int, slot: int, a: int, b: int, c: int, d: int) -> int` — Invoke the vtable slot using the `com_uupp_hr` calling signature and return its HRESULT.
- `com_call_ppup(obj: int, slot: int, a: int, b: int, c: int, d: int) -> int` — Invoke the vtable slot using the `com_ppup_hr` calling signature and return its HRESULT.
- `hr_failed(hr: int) -> bool` — Test whether an HRESULT represents failure.
- `hr_hex(hr: int) -> str` — Format the 32-bit HRESULT as hexadecimal.
- `hr_name(hr: int) -> str` — Return the name of a recognized HRESULT or its hexadecimal form.
- `ComResult.ok() -> bool` — Return whether the recorded HRESULT succeeded.
- `ComResult.message() -> str` — Format the recorded operation and HRESULT for diagnostics.
- `guid_write(addr: int, d1: int, d2: int, d3: int, d4a: int, d4b: int) -> None` — Write a GUID at the supplied native address.
- `guid_pack(buf: bytearray, offset: int, d1: int, d2: int, d3: int, d4a: int, d4b: int) -> None` — Write a GUID into a bytearray at the supplied offset.
- `guid_equal(a: int, b: int) -> bool` — Compare the 16 bytes of two native GUIDs.
- `guid_text(addr: int) -> str` — Format the GUID at a native address as text.
- `com_init() -> int` — Initialize COM in multithreaded mode on the calling thread.
- `com_uninit() -> None` — Balance a successful com_init call on the calling thread.
- `com_create(clsid: int, iid: int, out: int) -> int` — Create an in-process COM object and request the given interface.
- `mf_startup() -> int` — Start Media Foundation in lite mode for the package’s API version.
- `mf_shutdown() -> int` — Balance a successful mf_startup call and return the HRESULT.

### `mf_h264`

- `MFCreateMediaType(out: int) -> i32` — Create an IMFMediaType and write its interface pointer to caller-owned storage.
- `MFCreateSample(out: int) -> i32` — Create an IMFSample and write its interface pointer to caller-owned storage.
- `MFCreateMemoryBuffer(max_length: u32, out: int) -> i32` — Create a native buffer of the requested capacity and return its interface pointer through out.
- `mf_guid_table() -> int` — Allocate the decoder’s GUID table. The caller owns the allocation.
- `MfFrame.store(ptr: int, n: int) -> None` — Copy native bytes into the frame’s owned pixel storage.
- `mf_frame_store(f: MfFrame, ptr: int, n: int) -> None` — Copy native bytes into a supplied frame.
- `MfDecoder.g(index: int) -> int` — Get the native address of the GUID at the supplied table index.
- `MfDecoder.fail(what: str, hr: int) -> int` — Record the failed operation and HRESULT and return an error status.
- `MfDecoder.set_input_type(w: int, h: int) -> int` — Configure the transform input for H.264 with optional dimensions.
- `MfDecoder.set_output_nv12() -> int` — Select an NV12 output type supported by the transform.
- `MfDecoder.read_u32_attr(obj: int, gi: int, dflt: int) -> int` — Read a UINT32 attribute by GUID index or return the supplied default.
- `MfDecoder.read_output_format() -> int` — Read the negotiated dimensions, stride, crop and color metadata.
- `MfDecoder.make_out_sample() -> int` — Create the reusable output sample and backing buffer when required.
- `MfDecoder.release_out_sample() -> None` — Release any reusable output sample and its buffer.
- `MfDecoder.message(msg: int, param: int) -> int` — Send a transform message with its argument.
- `MfDecoder.push_range(d: list[int], start: int, end: int, pts: int) -> int` — Submit one complete encoded access unit from the half-open byte range with a 100 ns timestamp.
- `MfDecoder.push(au: list[int], pts: int) -> int` — Submit the entire byte list as one encoded access unit with a 100 ns timestamp.
- `MfDecoder.pull(f: MfFrame) -> int` — Pull one decoded frame, report that more input is needed or report a decoder error.
- `MfDecoder.read_sample(smp: int, f: MfFrame) -> int` — Read the native output sample into the supplied reusable frame.
- `MfDecoder.drain() -> int` — Signal end of stream and request remaining output. Pull until the decoder reports that it needs input.
- `MfDecoder.flush() -> int` — Discard queued input and output. Resume with a keyframe.
- `MfDecoder.close() -> None` — Release all decoder resources, including those acquired during a failed open.
- `mf_runtime_start() -> int` — Initialize COM on the calling thread and start Media Foundation. Return zero or the first failing HRESULT.
- `mf_runtime_stop() -> None` — Stop Media Foundation and balance the calling thread’s COM initialization.
- `mf_h264_open_into(dec: MfDecoder, w: int, h: int, low_latency: bool) -> None` — Configure a fresh caller-supplied decoder. Inspect its ok, err and hr fields.
- `mf_h264_open(w: int, h: int, low_latency: bool) -> MfDecoder` — Create a configured decoder. Zero dimensions defer size detection to the transform.

### `mf_nv12`

- `mf_fix(x: float) -> int` — Round a floating-point value to a fixed-point integer scaled by 65,536.
- `mf_yuv_coef(standard: int, full_range: bool) -> MfYuvCoef` — Compute BT.601 or BT.709 coefficient values for full or limited range.
- `mf_clamp255(v: int) -> int` — Clamp a channel to 0–255.
- `mf_nv12_planes(f: MfFrame, y: list[int], u: list[int], v: list[int]) -> None` — Append the visible image’s separate Y, U and V planes.
- `mf_nv12_append_i420(f: MfFrame, out: list[int]) -> None` — Append cropped planar I420 bytes in Y, U, V order.
- `mf_nv12_to_argb(f: MfFrame, c: MfYuvCoef, out: list[int]) -> None` — Append packed ARGB pixels from visible NV12 using the supplied coefficients.
- `mf_ppm_bytes(w: int, h: int, px: list[int]) -> list[int]` — Encode packed pixels as P6 PPM bytes, using RGB without alpha.
- `mf_ppm_write(path: str, w: int, h: int, px: list[int]) -> None` — Write a P6 PPM file from packed pixels.


## Verification

In a Windows x64 consumer project with the module installed, copy `tests/probe.tg` and `tests/decode_frame.tg` into the project. Build each with `daomai build TEST.tg --release -o test.exe` and run the executable before building the next one. The first fixture checks decoder startup, cleanup and buffer copies. The second decodes a synthetic 64×64 H.264 picture and checks the timestamp and all 6,144 I420 samples.

The same host accepted a synthetic 64×64 I_PCM picture. A 32×32 I_PCM access unit returned need-input even after drain. The fixture does not establish support for every H.264 picture size or coding mode.

## Module map

See [MODULE_MAP.md](MODULE_MAP.md) for source ownership, public API signatures and import/dependency edges.

