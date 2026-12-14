# COM layer (`mf_com`)

The small COM layer under the decoder. A COM interface pointer is an `int`; a method is called by its vtable slot.

```tigr
import mem
from mf_com import com_init, com_uninit, hr_failed, hr_name, guid_write, guid_text

def main() -> None:
    hr = com_init()
    if hr_failed(hr):
        print(hr_name(hr))
        return
    guid = mem.alloc(16)
    guid_write(guid, 0x62CE7E72, 0x4C71, 0x4D20, 0xB15D4528, 0x31A87D9D)
    print(guid_text(guid))        # CLSID of the H.264 decoder
    mem.free(guid)
    com_uninit()

main()
```

COM pointers passed to these functions must be valid and output buffers large enough; nothing is checked for you.

## Runtime

| Name | Behaviour |
|---|---|
| `com_init() -> int` | initialise COM, multithreaded, on the calling thread |
| `com_uninit() -> None` | balance a successful `com_init` |
| `com_create(clsid: int, iid: int, out: int) -> int` | create an in-process COM object |
| `mf_startup() -> int` | start Media Foundation in lite mode |
| `mf_shutdown() -> int` | balance a successful `mf_startup` |

The matching Windows calls are also exposed directly:

- `CoInitializeEx(reserved: int, flags: u32) -> i32`
- `CoUninitialize() -> None`
- `CoCreateInstance(clsid: int, outer: int, clsctx: u32, iid: int, out: int) -> i32`
- `MFStartup(version: u32, flags: u32) -> i32`
- `MFShutdown() -> i32`

## Objects and method calls

| Name | Behaviour |
|---|---|
| `com_method(obj: int, slot: int) -> int` | code address of a vtable slot |
| `com_addref(obj: int) -> int` | AddRef; returns the new count |
| `com_release(obj: int) -> int` | Release; returns the count left, or -1 for a null pointer |
| `com_qi(obj: int, iid: int, out: int) -> int` | QueryInterface |

`com_call_*(obj, slot, ...)` calls a method by slot and returns its HRESULT. `com_*_hr(code, this, ...)` calls a function pointer you already have. The suffix gives the argument types after `this`: `p` is a pointer or int, `u` is `u32`, `q` is a 64-bit integer, and `x` is no argument.

| By slot | By function pointer | Arguments after `this` |
|---|---|---|
| `com_call_x` | `com_x_hr` | none |
| `com_call_p` | `com_p_hr` | pointer |
| `com_call_pp` | `com_pp_hr` | pointer, pointer |
| `com_call_ppp` | `com_ppp_hr` | pointer, pointer, pointer |
| `com_call_u` | `com_u_hr` | u32 |
| `com_call_up` | `com_up_hr` | u32, pointer |
| `com_call_uup` | `com_uup_hr` | u32, u32, pointer |
| `com_call_upu` | `com_upu_hr` | u32, pointer, u32 |
| `com_call_pu` | `com_pu_hr` | pointer, u32 |
| `com_call_pq` | `com_pq_hr` | pointer, i64 |
| `com_call_q` | `com_q_hr` | i64 |
| `com_call_uupp` | `com_uupp_hr` | u32, u32, pointer, pointer |
| `com_call_ppup` | `com_ppup_hr` | pointer, pointer, u32, pointer |

`com_x_ul(code: int, this: int) -> u32` is the shape of AddRef and Release.

## HRESULT

| Name | Behaviour |
|---|---|
| `hr_failed(hr: int) -> bool` | true when negative |
| `hr_hex(hr: int) -> str` | `0x` and eight hex digits |
| `hr_name(hr: int) -> str` | name of a recognised HRESULT, else the hex form |
| `ComResult(hr, what)` | a status with `ok() -> bool` and `message() -> str` |

Constants: `S_OK`, `S_FALSE`, `E_NOINTERFACE`, `E_POINTER`, `E_FAIL`, `REGDB_E_CLASSNOTREG`, `RPC_E_CHANGED_MODE`, `MF_E_TRANSFORM_NEED_MORE_INPUT`, `MF_E_TRANSFORM_STREAM_CHANGE`, `MF_E_TRANSFORM_TYPE_NOT_SET`, `MF_E_NOTACCEPTING`, `MF_E_NO_MORE_TYPES`, `MF_E_ATTRIBUTENOTFOUND`, `MF_E_INVALIDMEDIATYPE`, `COINIT_MULTITHREADED`, `CLSCTX_INPROC_SERVER`, `MF_VERSION`, `MFSTARTUP_FULL`, `MFSTARTUP_LITE`.

## GUIDs

| Name | Behaviour |
|---|---|
| `guid_write(addr: int, d1: int, d2: int, d3: int, d4a: int, d4b: int) -> None` | write 16 bytes at a native address |
| `guid_pack(buf: bytearray, offset: int, d1: int, d2: int, d3: int, d4a: int, d4b: int) -> None` | the same into a `bytearray` |
| `guid_equal(a: int, b: int) -> bool` | compare two GUIDs in memory |
| `guid_text(addr: int) -> str` | format as `{XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX}` |

`d4a` and `d4b` are the two halves of the last eight bytes, written in the order they read in the text form.
