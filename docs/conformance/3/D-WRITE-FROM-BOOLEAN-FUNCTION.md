- **D-WRITE-FROM-BOOLEAN-FUNCTION — WRITE and RELEASE do not take a boolean function in the FROM phrase.** §2023:14.9.51.3 SR4
  says that a function in the FROM phrase of a WRITE "shall reference an alphanumeric or national function". SR11 of the same
  clause says "an alphanumeric, boolean, or national function" for a WRITE without the FILE phrase. Wise Owl COBOL applies
  both rules, and the stricter one decides: `WRITE R FROM FUNCTION BOOLEAN-OF-INTEGER (5 8)` is refused (COBOL1914). RELEASE
  has the stricter rule alone (§2023:14.9.32.3 SR2), and COBOL-2002 and COBOL-2014 have it for WRITE (§2002:14.8.47.2 SR4,
  §2014:14.9.47.2 SR4). Both rules only restrict, so a program that obeys the two is accepted by every compiler. To write such
  a value, MOVE it to the record or to a boolean item first. REWRITE accepts the function: it has the counterpart of SR11
  (§2023:14.9.35.3 SR9) and no counterpart of SR4.
  <!-- maintainers: Pinned by `conformance:cases/14.9.51-WRITE/w-from-boolean-function`. -->
