# Frames and colour

## MfFrame

| Field | Meaning |
|---|---|
| `width`, `height` | size of the visible picture |
| `coded_width`, `coded_height` | size of the decoded surface |
| `stride` | bytes per row |
| `crop_x`, `crop_y` | top-left of the visible picture inside the surface |
| `pts` | time stamp passed to `push`, in 100 ns units |
| `matrix` | `MF_MATRIX_BT709` (1), `MF_MATRIX_BT601` (2) or `MF_MATRIX_UNKNOWN` (0), from `mf_h264` |
| `nominal_range` | `MF_RANGE_FULL` (1), `MF_RANGE_LIMITED` (2) or `MF_RANGE_UNKNOWN` (0), from `mf_h264` |
| `data` | the NV12 bytes, packed |

The NV12 layout is `coded_height` rows of `stride` luma bytes, then `coded_height / 2` rows of `stride` bytes of interleaved U and V.

`data` is **packed**: each `int` holds 8 bytes, little-endian. So `len(data)` is not the byte count. Read a byte with `mf_byte_at(frame.data, i)` from `mf_nv12`.

`MfFrame.store(ptr, n)`, or `mf_frame_store(frame, ptr, n)`, copies `n` bytes from a native address into `data`. The decoder uses it; you only need it to build frames yourself, as below.

## Converting

```tigr
import mem
from mf_h264 import MfFrame
from mf_nv12 import MF_BT709, mf_yuv_coef, mf_nv12_append_i420, mf_nv12_to_argb, mf_ppm_bytes

def main() -> None:
    # A 2x2 grey frame: 4 luma bytes, then one U,V pair.
    source = mem.alloc(6)
    mem.fill(source, 128, 6)
    frame = MfFrame()
    frame.store(source, 6)
    mem.free(source)
    frame.width = 2
    frame.height = 2
    frame.coded_width = 2
    frame.coded_height = 2
    frame.stride = 2

    i420: list[int] = []
    mf_nv12_append_i420(frame, i420)
    print(len(i420))                  # 6

    argb: list[int] = []
    mf_nv12_to_argb(frame, mf_yuv_coef(MF_BT709, False), argb)
    print(len(argb))                  # 4

    ppm = mf_ppm_bytes(frame.width, frame.height, argb)
    print(len(ppm))                   # 23

main()
```

All the output functions **append** to the list you pass, so clear it between frames (`list.clear()` keeps the capacity, so a reused list is about three times cheaper than a new one). `mf_nv12_to_argb_into(frame, coef, out, offset)` writes by index into a list you allocated once (`[0] * (width * height)`) and is the fastest of them.

For display, `mf_nv12_to_argb_smooth(frame, address, threads)` writes BT.601 pixels with linearly filtered chroma straight to memory (`mem.address_of(pixels)`), using several threads for large pictures. It needs a compiled program (`daomai build`) and returns False for odd sizes.

`pull` overwrites `frame.data` in place when the new picture has the same size as the last one, so pass the same `MfFrame` for the whole stream and copy `data` if you need to keep a picture.

## Choosing coefficients

`mf_yuv_coef(standard, full_range)` takes `MF_BT601` (601) or `MF_BT709` (709). These are not the values of `MfFrame.matrix`, so translate them:

- standard: `MF_BT709` when `frame.matrix == MF_MATRIX_BT709`, `MF_BT601` when it is `MF_MATRIX_BT601`.
- full_range: `frame.nominal_range == MF_RANGE_FULL`.

A value of 0 means the stream did not declare it; choose a default that suits your source. Any `standard` other than `MF_BT709` gives the BT.601 coefficients.

The conversion is scalar reference code with 16 fractional bits. Chroma is taken from the nearest sample, without interpolation. Alpha is 255.

## API

Import these from `mf_nv12`. `mf_nv12_to_argb` is also in `mfdecode`.

| Name | Behaviour |
|---|---|
| `mf_yuv_coef(standard: int, full_range: bool) -> MfYuvCoef` | fixed-point conversion coefficients |
| `mf_nv12_planes(f: MfFrame, y: list[int], u: list[int], v: list[int]) -> None` | append the visible Y, U and V planes separately |
| `mf_nv12_append_i420(f: MfFrame, out: list[int]) -> None` | append Y, then U, then V |
| `mf_nv12_to_argb(f: MfFrame, c: MfYuvCoef, out: list[int]) -> None` | append `width * height` pixels as `0xAARRGGBB` |
| `mf_ppm_bytes(w: int, h: int, px: list[int]) -> list[int]` | P6 PPM bytes (RGB, alpha dropped) |
| `mf_ppm_write(path: str, w: int, h: int, px: list[int]) -> None` | write that PPM to a file |
| `mf_byte_at(data: list[int], i: int) -> int` | byte `i` of a packed buffer |
| `mf_fix(x: float) -> int` | round to fixed point scaled by 65,536 |
| `mf_clamp255(v: int) -> int` | clamp to 0..255 |

`MfYuvCoef` has the fields `y_off`, `y_mul`, `cr_r`, `cb_g`, `cr_g` and `cb_b`.
