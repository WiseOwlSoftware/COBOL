      *>--- conformance-case
      *> id: subtract_corresponding_strong_and_national_groups
      *> rules: [2002-SR-14.8.40.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.40.2 SR6: the operands of SUBTRACT CORRESPONDING
      *> "shall be alphanumeric group items, national group items, or
      *> strongly-typed group items".
      *> The first statement has two strongly typed groups: 10 - 4 is
      *> 6. The second has two national groups: 12 - 7 is 5.
      *> Fails if one of these kinds of group is refused, or if its
      *> subordinate items are not paired.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCKINDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF STRONG.
          05 P PIC 9(3).
       01 S1 TYPE T1.
       01 S2 TYPE T1.
       01 N1 GROUP-USAGE NATIONAL.
          05 Q PIC 9(3) VALUE 7.
       01 N2 GROUP-USAGE NATIONAL.
          05 Q PIC 9(3) VALUE 12.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 4 TO P OF S1
           MOVE 10 TO P OF S2
           SUBTRACT CORRESPONDING S1 FROM S2
           MOVE P OF S2 TO E
           DISPLAY "STRONG " E
           SUBTRACT CORRESPONDING N1 FROM N2
           MOVE Q OF N2 TO E
           DISPLAY "NATIONAL " E
           STOP RUN.
