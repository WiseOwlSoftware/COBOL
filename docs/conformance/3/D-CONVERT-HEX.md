- **D-CONVERT-HEX — CONVERT — `HEX` in the destination-format is optional (§2023:15.19.2 against §2023:15.19.1 and §2023:15.19.4).** This entry
  speaks for COBOL-2023, the edition that has the function. The printed general format puts `HEX` after `ALPHANUMERIC` (`ANUM`) or `NATIONAL`
  (`NAT`) in braces, with no brackets around it (page 830), so that by the diagram alone the destination would be ANUM HEX, NAT HEX or BYTE.
  The rest of the clause has the destination without it: the table of `§2023:15.19.1` gives a function type for "ALPHANUMERIC alone" and for
  "NATIONAL alone"; `§2023:15.19.4 RV1` and `§2023:15.19.4 RV3` say what is returned "When the destination-format is ANUM" and "When the
  destination-format is NAT", beside RV2 and RV4 for ANUM HEX and NAT HEX; and example b of NOTE 3 writes `CONVERT (X"41" HEX ANUM)`.
  A required `HEX` would leave those rules without a program.
  **Determination:** the diagram lacks the brackets. `ANUM` and `NAT` are destination-formats with and without `HEX`; `BYTE` never has it.
  <!-- maintainers: Witness: `conformance:cases/15.19.1-CONVERT-function/convert_formats_types_and_digits`. -->
