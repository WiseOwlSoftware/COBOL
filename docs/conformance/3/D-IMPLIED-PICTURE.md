- **D-IMPLIED-PICTURE — the PICTURE implied when a report group entry's VALUE clause has several literals (§2023:13.15.3 SR14;
  §2002:13.13.2 SR14; §2014:13.15.2 SR14)**: the rule lets the PICTURE clause be omitted when "an alphanumeric, boolean or national
  literal" is specified in the VALUE clause and implies one PICTURE whose "length is the length of the literal". A repeating entry's
  VALUE clause has one literal for each repetition (§2023:13.18.63.3 SR35), and the rule does not say which one gives the length. The omission
  itself is allowed: the standard's own example (§2023:D.20.6.2) writes `COLS ARE 13, 35, 56 VALUES ARE "THIS" "NEXT" "SOME" "YEAR" "YEAR"
  "DAY".` with no PICTURE clause. Determination: the entry has one PICTURE, of the literals' class and of the LONGEST literal's length, so no
  literal is truncated and a shorter one is followed by spaces (`COLUMNS 1, 6, 11 VALUES "THIS" "DAY" "NEXT"` is three `X(4)` items). When
  the literals are not all of one class, or one of them is numeric or of zero length, no PICTURE is implied and the entry is refused for want
  of a PICTURE clause (COBOL2247). <!-- maintainers: Witnesses: `conformance:cases/13.15-Report-group-description/pb8077_several_literals_imply_the_picture`,
  `conformance:cases/13.15-Report-group-description/pb8077-literals-of-two-classes`. -->
