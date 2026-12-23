      *>--- conformance-case
      *> id: pb7915-max-national-numeric-edited-to-alphanumeric
      *> rules: [RV-15.59.1-T1.5, 2014-RV-15.55-T1.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7915. MAX of two numeric-edited items of usage
      *> national is a national function (§2023:15.59.1,
      *> §2002:15.47), and a national sending operand may not be moved
      *> to an alphanumeric item (§2023:14.9.25.3 SR10,
      *> §2002:14.8.24.2 SR8). Refused at 2002, 2014 and 2023.
      *> The control is pb7915_max_min_national_numeric_edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB7915MAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC Z9 USAGE NATIONAL.
       01 E2 PIC Z9 USAGE NATIONAL.
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO E1
           MOVE 12 TO E2
           MOVE FUNCTION MAX (E1 E2) TO X
           STOP RUN.
