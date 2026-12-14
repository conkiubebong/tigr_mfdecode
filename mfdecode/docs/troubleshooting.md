# Troubleshooting

## The decoder does not open

Print `decoder.err`. When it says the H.264 decoder is not installed (`REGDB_E_CLASSNOTREG`), the Windows edition is probably an N or KN edition without the Media Feature Pack.

`RPC_E_CHANGED_MODE` from `CoInitializeEx` means the thread already initialised COM in another mode. This package asks for multithreaded mode.

## `pull` returns `MF_PULL_NEED_INPUT`

The decoder has no picture ready. Push the next access unit, or at the end of the stream call `drain()` and pull again. Each push must be one complete access unit.

## `push` returns `MF_PUSH_NOT_ACCEPTING`

Pull until `MF_PULL_NEED_INPUT`, then push the same unit again.

## The pixel values look wrong

`MfFrame.data` is packed, 8 bytes per `int`; read it with `mf_byte_at` or one of the converters, and remember `stride`, `crop_x` and `crop_y`. For wrong colours, check the [coefficient choice](frames.md#choosing-coefficients).

## Picture sizes and coding modes

The repository test decodes one synthetic 64x64 picture. It does not establish support for every H.264 picture size or coding mode. An earlier manual check on the same host, which has no test in the repository, saw a 64x64 I_PCM picture accepted, while a 32x32 I_PCM access unit still returned need-input after `drain()`.
