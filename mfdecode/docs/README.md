# tigr_mfdecode documentation

- [Decoding H.264](decoding.md): open a decoder, push access units, pull frames, drain, flush and close.
- [Frames and colour](frames.md): the `MfFrame` layout and conversion to I420, ARGB and PPM.
- [COM layer](com.md): HRESULT, GUID and COM helpers in `mf_com`.
- [Troubleshooting](troubleshooting.md): failed opens, missing frames and known limits.
- [Development](development.md): source layout, building from a checkout and tests.

## Platform

Windows x64 only. The package calls `ole32.dll` and `mfplat.dll` and creates the Windows H.264 decoder transform (`CLSID_CMSH264DecoderMFT`). It also uses the built-in `mem` and `fs` modules. No other platform is supported or verified.

## Data flow

```mermaid
flowchart LR
    A[H.264 access unit] -->|push| D[MfDecoder]
    D -->|pull| F[MfFrame: NV12]
    F --> I[I420 bytes]
    F --> P[ARGB pixels]
    P --> M[PPM file]
```

Decoding is synchronous, on one thread, with output in system memory.

See also the [module map](../MODULE_MAP.md).
