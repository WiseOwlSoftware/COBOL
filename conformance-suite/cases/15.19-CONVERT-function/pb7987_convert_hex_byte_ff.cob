*>--- conformance-case
*> id: pb7987_convert_hex_byte_ff
*> rules: [RV-15.19.4-1, RV-15.19.4-5]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:15.19.4 RV1, RV5: the returned characters represent the value of the digits. X"FF" is the character whose
*> hexadecimal value is FF, so CONVERT("FF" HEX ANUM) equals it, as CONVERT("FE" HEX ANUM) equals X"FE", and converting a
*> value to hexadecimal digits and back returns the value.
identification division.
program-id. rc25c.
data division.
working-storage section.
01 x pic x value x"ff".
01 z pic x value x"fe".
01 y pic x.
procedure division.
  move function convert("FE" hex anum) to y
  if y = z display "FE eq" else display "FE ne" end-if
  move function convert("FF" hex anum) to y
  if y = x display "FF eq" else display "FF ne" end-if
  move function convert("FF" hex byte) to y
  if y = x display "FF byte eq" else display "FF byte ne" end-if
  if function convert(function convert(x anum anum hex) hex anum) = x display "round trip" else display "changed" end-if
  stop run.
