---
cells: ["`usage-c-integer`", "Usages named for the integers of the C language: `SIGNED-SHORT`, `UNSIGNED-SHORT`, `SIGNED-INT`, `UNSIGNED-INT`, `SIGNED-LONG`, `UNSIGNED-LONG`, `BINARY-INT`, `BINARY-LONG-LONG`, `BINARY-C-LONG`", "GnuCOBOL", "flagged", "`BINARY-SHORT`, `BINARY-LONG`, `BINARY-DOUBLE`, `SIGNED` or `UNSIGNED` (§2023:13.18.60.4 GR12)"]
---
**Each is a fixed-width binary usage of the standard by another name**, with no PICTURE clause:

| Written | Is | Bytes |
|---|---|---|
| `SIGNED-SHORT`, `UNSIGNED-SHORT` | `BINARY-SHORT SIGNED`, `BINARY-SHORT UNSIGNED` | 2 |
| `SIGNED-INT`, `UNSIGNED-INT` | `BINARY-LONG SIGNED`, `BINARY-LONG UNSIGNED` | 4 |
| `BINARY-INT` | `BINARY-LONG` | 4 |
| `SIGNED-LONG`, `UNSIGNED-LONG` | `BINARY-DOUBLE SIGNED`, `BINARY-DOUBLE UNSIGNED` | 8 |
| `BINARY-LONG-LONG`, `BINARY-C-LONG` | `BINARY-DOUBLE` | 8 |

- **The long ones have eight bytes on every platform.** GnuCOBOL gives `SIGNED-LONG`, `UNSIGNED-LONG` and `BINARY-C-LONG` the size of the host's C `long`, eight bytes on Linux and four on Windows. A program here has one record layout everywhere, and eight bytes hold every
  value of either.
- **The sign.** `BINARY-INT`, `BINARY-LONG-LONG` and `BINARY-C-LONG` take the phrase `SIGNED` or `UNSIGNED`, as the standard's usages do. The other six say it in the word and take none (COBOL4733).
- **The edition.** The words are accepted at every edition, COBOL-85 included, which has no fixed-width binary usage: a vendor's usage is no element of a later standard.
- **The words are not reserved**, as for `usage-comp-x`.
