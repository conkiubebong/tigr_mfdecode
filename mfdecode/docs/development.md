# Development

## Source layout

| Path | Content |
|---|---|
| `mfdecode/__init__.tg` | the `mfdecode` entry point |
| `mfdecode/interop/mf_com.tg` | COM, HRESULT, GUID and runtime helpers |
| `mfdecode/decode/mf_h264.tg` | the decoder |
| `mfdecode/pixels/mf_nv12.tg` | pixel conversion and PPM |
| `mf_com.tg`, `mf_h264.tg`, `mf_nv12.tg` | the public imports of those names, at the repository root |

## Building from a checkout

Put the repository root in the search path:

```
daomai build --path <repo> app.tg --release -o app.exe
```

In a project with the module installed, `daomai build app.tg --release -o app.exe` is enough.

## Tests

Run from the repository root on Windows x64:

```
daomai run --path . tests/decode_frame.tg
daomai run --path . tests/probe.tg
```

- `decode_frame.tg` decodes a synthetic 64x64 picture and checks the time stamp and all 6,144 I420 samples.
- `probe.tg` checks decoder open and close and the frame buffer copy. It currently stops with `assertion failed`: it still expects `len(frame.data) == 3`, but `data` has been packed 8 bytes per `int` since commit 80a73f9, so the length is 1.

See the [module map](../MODULE_MAP.md) for public names and import edges.
