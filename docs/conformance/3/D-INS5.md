- **D-INS5 — a character that is not a digit, put by INSPECT REPLACING or CONVERTING into the position of a signed item that
  carries its over-punched sign (§2023:14.9.22.4 GR4 d) and GR17, §2014:14.9.21.3 GR4 d) and GR17, §2002:14.8.21.3 GR3 d) and GR16,
  §1985:VI.6.18.4 GR3 c) and GR15).** The item is inspected "as though it had been moved to an unsigned numeric data item … excluding any
  separate sign position", each occurrence matched "is replaced by literal-3", and "the original value of the sign is retained". With SIGN
  SEPARATE the sign has a position of its own and all three hold whatever the replacement is: `-123` with `2` replaced by `Z` is `-1Z3`.
  Without it the sign is a property of a digit (the implementor's representation, §2023:13.18.52.4 GR4), and a position that holds no digit
  has no representation of a sign. **Determination:** the replacement stands as the phrase wrote it, and the item then holds no sign; a digit
  in that position, a zero included, takes the retained sign, whatever the other positions hold. `-123` with the sign on the last digit
  (`12L`) gives `1ZL` for `2` by `Z`, `12*` for `3` by `*` and `ABC` for CONVERTING `123` TO `ABC`. A later INSPECT that puts a digit back
  finds no sign to retain and the item is positive. The rules require the replacement and say nothing of how a sign over a character that is not a digit
  looks, so the choice that leaves the required character intact is taken.
  **Measured, GnuCOBOL 3.2**: a letter stays (`12Z`, `Z23`) and CONVERTING gives `ABC`, as here; for a negative item it sets bit 6 of the character,
  so `*` becomes `j` and a space becomes `` ` ``. **IBM Enterprise COBOL**'s zoned sign is the zone half
  of the byte, so a sign laid over the replacement would make another character of it (not measured). Either way changes the character the
  statement was told to put there, and neither is followed. <!-- maintainers: Code sites: `ZonedImage.InspectedDigits` and `ZonedImage.RetainSign`; pinned by
  `conformance:wiseowl/cases/14.9.22-INSPECT/pb8184_inspect_overpunched_sign`, beside
  `conformance:cases/14.9.22-INSPECT/pb8184_inspect_signed_separate_characters` for what the text decides. -->
