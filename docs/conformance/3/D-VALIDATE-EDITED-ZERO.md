- **D-VALIDATE-EDITED-ZERO — an item whose digit positions are all `Z` passes format validation when it holds the edit of zero, all spaces (§2002:13.16.38.3 GR14; §2014:13.18.40.3 GR14; §2023:13.18.40.4 GR15).** The PICTURE clause's rule for the
  VALIDATE statement states, symbol by symbol, what each character position "will be checked to contain". For `PIC ZZ.ZZ` two of its
  statements cannot hold of a zero: "The symbol '.' (period) represents a character position that will be checked to contain the
  character period", and a `Z` right of the decimal point that is not the rightmost digit position is checked to contain "a numeric
  character in the range 0 through 9". The editing rules give a zero in such an item no period and no digit: "If the value is zero, all
  character positions" hold the space (rule 7 b) of the editing rules). Read position by position, no content that `MOVE ZERO` can store would pass, and VALIDATE would
  report the program's own correct data. Wise Owl COBOL therefore checks an edited item against the results of editing: a content is
  valid when some value, edited by the item's PICTURE, produces it. All spaces is valid in `ZZ.ZZ`; `"  .  "`, which editing never
  produces, is invalid; and in every other item the two readings agree on the period. The item's DEFAULT clause still applies to all
  spaces (§2014:13.18.17.3 GR1 a) names that content by itself). The choice is the implementor's: the USAGE clause says of the check
  against the PICTURE clause "Rules for compatibility are implementor-defined" (§2023:13.18.60.4 GR3; §2014:13.18.60.3 GR3;
  §2002:13.16.58.3 GR3), so another compiler may report the all-space content invalid. The
  zeros of `Z,ZZZ.ZZ`, `**.**` (a digit is asked for right after the period), `$$.$$` and `--.--` are valid by the same choice.
  <!-- maintainers: The witness is in no portable suite: `conformance:cases/13.18.40-PICTURE/pb7750_validate_edited_zero`. -->
