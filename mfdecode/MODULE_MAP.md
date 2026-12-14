# Module map

Generated from the current .tg source tree for **tigr-mfdecode**.

- Distribution/import identifiers: `mfdecode, mf_com, mf_h264, mf_nv12`
- Paths below are relative to the repository root.

## Capabilities

Install with `daomai install tigr-mfdecode`. Imports: `mfdecode`, `mf_com`, `mf_h264`, `mf_nv12`. No external Tigr packages. Uses the Windows Media Foundation H.264 transform, COM, `mem` and `fs`. See the [decoding example](docs/decoding.md).

| Task | Public API | Source owner |
| --- | --- | --- |
| Initialize COM and Media Foundation and work with HRESULTs and GUIDs | `com_init`, `mf_startup`, `hr_name`, `guid_pack` | `mfdecode/interop/mf_com.tg` |
| Open the Media Foundation decoder and push, pull, drain or flush frames | `mf_h264_open`, `MfDecoder`, `MfFrame` | `mfdecode/decode/mf_h264.tg` |
| Convert cropped NV12 frames to I420 or ARGB | `mf_nv12_append_i420`, `mf_nv12_to_argb` | `mfdecode/pixels/mf_nv12.tg` |

The native consumer target is Windows x64. Feed complete H.264 access units and pull NV12 frames. Keep COM startup and cleanup on the same thread.

## Source ownership

- `mfdecode/interop/mf_com.tg`
- `mfdecode/decode/mf_h264.tg`
- `mfdecode/pixels/mf_nv12.tg`

- `mfdecode/__init__.tg`
- `mf_com.tg`
- `mf_h264.tg`
- `mf_nv12.tg`

## Public API

- `mfdecode/interop/mf_com.tg` — `ComResult`
- `mfdecode/decode/mf_h264.tg` — `MfDecoder`, `MfFrame`
- `mfdecode/pixels/mf_nv12.tg` — `MfYuvCoef`, `MF_BT601`, `MF_BT709`
- `mfdecode/interop/mf_com.tg` — `CoCreateInstance(clsid: int, outer: int, clsctx: u32, iid: int, out: int)`
- `mfdecode/interop/mf_com.tg` — `CoInitializeEx(reserved: int, flags: u32)`
- `mfdecode/interop/mf_com.tg` — `com_addref(obj: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_p(obj: int, slot: int, a: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_pp(obj: int, slot: int, a: int, b: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_ppp(obj: int, slot: int, a: int, b: int, c: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_ppup(obj: int, slot: int, a: int, b: int, c: int, d: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_pq(obj: int, slot: int, a: int, b: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_pu(obj: int, slot: int, a: int, b: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_q(obj: int, slot: int, a: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_u(obj: int, slot: int, a: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_up(obj: int, slot: int, a: int, b: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_upu(obj: int, slot: int, a: int, b: int, c: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_uup(obj: int, slot: int, a: int, b: int, c: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_uupp(obj: int, slot: int, a: int, b: int, c: int, d: int)`
- `mfdecode/interop/mf_com.tg` — `com_call_x(obj: int, slot: int)`
- `mfdecode/interop/mf_com.tg` — `com_create(clsid: int, iid: int, out: int)`
- `mfdecode/interop/mf_com.tg` — `com_init()`
- `mfdecode/interop/mf_com.tg` — `com_method(obj: int, slot: int)`
- `mfdecode/interop/mf_com.tg` — `com_p_hr(code: int, this: int, a: int)`
- `mfdecode/interop/mf_com.tg` — `com_pp_hr(code: int, this: int, a: int, b: int)`
- `mfdecode/interop/mf_com.tg` — `com_ppp_hr(code: int, this: int, a: int, b: int, c: int)`
- `mfdecode/interop/mf_com.tg` — `com_ppup_hr(code: int, this: int, a: int, b: int, c: u32, d: int)`
- `mfdecode/interop/mf_com.tg` — `com_pq_hr(code: int, this: int, a: int, b: i64)`
- `mfdecode/interop/mf_com.tg` — `com_pu_hr(code: int, this: int, a: int, b: u32)`
- `mfdecode/interop/mf_com.tg` — `com_q_hr(code: int, this: int, a: i64)`
- `mfdecode/interop/mf_com.tg` — `com_qi(obj: int, iid: int, out: int)`
- `mfdecode/interop/mf_com.tg` — `com_release(obj: int)`
- `mfdecode/interop/mf_com.tg` — `com_u_hr(code: int, this: int, a: u32)`
- `mfdecode/interop/mf_com.tg` — `com_uninit()`
- `mfdecode/interop/mf_com.tg` — `com_up_hr(code: int, this: int, a: u32, b: int)`
- `mfdecode/interop/mf_com.tg` — `com_upu_hr(code: int, this: int, a: u32, b: int, c: u32)`
- `mfdecode/interop/mf_com.tg` — `com_uup_hr(code: int, this: int, a: u32, b: u32, c: int)`
- `mfdecode/interop/mf_com.tg` — `com_uupp_hr(code: int, this: int, a: u32, b: u32, c: int, d: int)`
- `mfdecode/interop/mf_com.tg` — `com_x_hr(code: int, this: int)`
- `mfdecode/interop/mf_com.tg` — `com_x_ul(code: int, this: int)`
- `mfdecode/interop/mf_com.tg` — `CoUninitialize()`
- `mfdecode/interop/mf_com.tg` — `guid_equal(a: int, b: int)`
- `mfdecode/interop/mf_com.tg` — `guid_pack(buf: bytearray, offset: int, d1: int, d2: int, d3: int, d4a: int, d4b: int)`
- `mfdecode/interop/mf_com.tg` — `guid_text(addr: int)`
- `mfdecode/interop/mf_com.tg` — `guid_write(addr: int, d1: int, d2: int, d3: int, d4a: int, d4b: int)`
- `mfdecode/interop/mf_com.tg` — `hr_failed(hr: int)`
- `mfdecode/interop/mf_com.tg` — `hr_hex(hr: int)`
- `mfdecode/interop/mf_com.tg` — `hr_name(hr: int)`
- `mfdecode/interop/mf_com.tg` — `message(self)`
- `mfdecode/interop/mf_com.tg` — `mf_shutdown()`
- `mfdecode/interop/mf_com.tg` — `mf_startup()`
- `mfdecode/interop/mf_com.tg` — `MFShutdown()`
- `mfdecode/interop/mf_com.tg` — `MFStartup(version: u32, flags: u32)`
- `mfdecode/interop/mf_com.tg` — `ok(self)`
- `mfdecode/decode/mf_h264.tg` — `close(self)`
- `mfdecode/decode/mf_h264.tg` — `drain(self)`
- `mfdecode/decode/mf_h264.tg` — `fail(self, what: str, hr: int)`
- `mfdecode/decode/mf_h264.tg` — `flush(self)`
- `mfdecode/decode/mf_h264.tg` — `g(self, index: int)`
- `mfdecode/decode/mf_h264.tg` — `make_out_sample(self)`
- `mfdecode/decode/mf_h264.tg` — `message(self, msg: int, param: int)`
- `mfdecode/decode/mf_h264.tg` — `mf_frame_store(f: MfFrame, ptr: int, n: int)`
- `mfdecode/decode/mf_h264.tg` — `mf_guid_table()`
- `mfdecode/decode/mf_h264.tg` — `mf_h264_open_into(dec: MfDecoder, w: int, h: int, low_latency: bool)`
- `mfdecode/decode/mf_h264.tg` — `mf_h264_open(w: int, h: int, low_latency: bool)`
- `mfdecode/decode/mf_h264.tg` — `mf_runtime_start()`
- `mfdecode/decode/mf_h264.tg` — `mf_runtime_stop()`
- `mfdecode/decode/mf_h264.tg` — `MFCreateMediaType(out: int)`
- `mfdecode/decode/mf_h264.tg` — `MFCreateMemoryBuffer(max_length: u32, out: int)`
- `mfdecode/decode/mf_h264.tg` — `MFCreateSample(out: int)`
- `mfdecode/decode/mf_h264.tg` — `pull(self, f: MfFrame)`
- `mfdecode/decode/mf_h264.tg` — `push_range(self, d: list[int], start: int, end: int, pts: int)`
- `mfdecode/decode/mf_h264.tg` — `push(self, au: list[int], pts: int)`
- `mfdecode/decode/mf_h264.tg` — `read_output_format(self)`
- `mfdecode/decode/mf_h264.tg` — `read_sample(self, smp: int, f: MfFrame)`
- `mfdecode/decode/mf_h264.tg` — `read_u32_attr(self, obj: int, gi: int, dflt: int)`
- `mfdecode/decode/mf_h264.tg` — `release_out_sample(self)`
- `mfdecode/decode/mf_h264.tg` — `set_input_type(self, w: int, h: int)`
- `mfdecode/decode/mf_h264.tg` — `set_output_nv12(self)`
- `mfdecode/decode/mf_h264.tg` — `store(self, ptr: int, n: int)`
- `mfdecode/pixels/mf_nv12.tg` — `mf_byte_at(data: list[int], i: int)`
- `mfdecode/pixels/mf_nv12.tg` — `mf_clamp255(v: int)`
- `mfdecode/pixels/mf_nv12.tg` — `mf_fix(x: float)`
- `mfdecode/pixels/mf_nv12.tg` — `mf_nv12_append_i420(f: MfFrame, out: list[int])`
- `mfdecode/pixels/mf_nv12.tg` — `mf_nv12_planes(f: MfFrame, y: list[int], u: list[int], v: list[int])`
- `mfdecode/pixels/mf_nv12.tg` — `mf_nv12_to_argb(f: MfFrame, c: MfYuvCoef, out: list[int])`
- `mfdecode/pixels/mf_nv12.tg` — `mf_ppm_bytes(w: int, h: int, px: list[int])`
- `mfdecode/pixels/mf_nv12.tg` — `mf_ppm_write(path: str, w: int, h: int, px: list[int])`
- `mfdecode/pixels/mf_nv12.tg` — `mf_yuv_coef(standard: int, full_range: bool)`

## Package entry points

- `mfdecode` → `mfdecode/__init__.tg`
- `mf_com` → `mf_com.tg`
- `mf_h264` → `mf_h264.tg`
- `mf_nv12` → `mf_nv12.tg`

## Dependencies

- `mfdecode/interop/mf_com.tg` → `mem`
- `mfdecode/decode/mf_h264.tg` → `mem`
- `mfdecode/decode/mf_h264.tg` → `mf_com`
- `mfdecode/pixels/mf_nv12.tg` → `fs`
- `mfdecode/pixels/mf_nv12.tg` → `mf_h264`
- `mf_com.tg` → `mfdecode.interop.mf_com`
- `mf_h264.tg` → `mf_com`
- `mf_h264.tg` → `mfdecode.decode.mf_h264`
- `mf_nv12.tg` → `mf_h264`
- `mf_nv12.tg` → `mfdecode.pixels.mf_nv12`
- `mfdecode/__init__.tg` → `mfdecode.decode.mf_h264`
- `mfdecode/__init__.tg` → `mfdecode.pixels.mf_nv12`

## Documentation and tests

- [Documentation](docs/README.md)
- Tests: `tests/probe.tg`, `tests/decode_frame.tg` (see [Development](docs/development.md)).
