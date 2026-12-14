# tigr-mfdecode

H.264 decoding for native Windows x64 Tigr programs, using the decoder built into Windows (Media Foundation). Feed complete access units, pull NV12 frames, and convert them to I420, ARGB or PPM.

## Install

```
daomai install tigr-mfdecode
```

No external Tigr packages. The host needs the Windows Media Foundation H.264 decoder.

## Quick start

```tigr
from mfdecode import mf_h264_open

def main() -> None:
    decoder = mf_h264_open(0, 0, True)    # size hints 0, low latency
    if decoder.ok:
        print("decoder ready")
    else:
        print(decoder.err)
    decoder.close()                        # needed even if open failed

main()
```

## Imports

| Import | Gives | Page |
|---|---|---|
| `mfdecode` | `mf_h264_open`, `MfDecoder`, `MfFrame`, `mf_nv12_to_argb` | [Decoding](mfdecode/docs/decoding.md) |
| `mf_h264` | the decoder, its statuses and runtime start and stop | [Decoding](mfdecode/docs/decoding.md) |
| `mf_nv12` | NV12 to I420, ARGB and PPM | [Frames and colour](mfdecode/docs/frames.md) |
| `mf_com` | COM, HRESULT and GUID helpers | [COM layer](mfdecode/docs/com.md) |

Full index: [mfdecode/docs/README.md](mfdecode/docs/README.md). Licence: [MIT](mfdecode/LICENSE-MIT) or [Apache-2.0](mfdecode/LICENSE-APACHE).
