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
- `probe.tg` checks decoder open and close and that `MfFrame.store` copies 3 bytes into one packed word, read back with `mf_byte_at`.

See the [module map](../MODULE_MAP.md) for public names and import edges.
