      *>--- conformance-case
      *> id: inspect_all_ended_by_a_leading_phrase
      *> rules: [2002-GR-14.8.21.3-9, 2014-GR-14.9.21.3-10,
      *>    GR-14.9.22.4-10, 2002-GR-14.8.21.3-15,
      *>    2014-GR-14.9.21.3-16, GR-14.9.22.4-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.4 GR10 (§2014:14.9.21.3 GR10, §2002:14.8.21.3
      *> GR9): "Both the ALL and LEADING phrases are transitive across
      *> the operands that follow them until another ALL or LEADING
      *> phrase is encountered." GR16 (GR16, GR15) says the same of
      *> REPLACING.
      *> S is CABCACAD: C at 1, 4 and 6, A at 2, 5 and 7, B at 3, D
      *> at 8. The C at 1 alone is a leading one.
      *> T1 ALL "A" "B" LEADING "C": three A, one B and the C at 1: 5.
      *>    If ALL went on, every C would count: 7.
      *> T2 LEADING "C" "D" ALL "A": the C at 1, no D, three A: 4. If
      *>    LEADING went on, no A would count: 1.
      *> R1 ALL "A" BY "1" "B" BY "2" LEADING "C" BY "3": 312C1C1D. If
      *>    ALL went on: 3123131D.
      *> R2 LEADING "C" BY "3" "D" BY "4" ALL "A" BY "1": 31BC1C1D. If
      *>    LEADING went on: 3ABCACAD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSALLLD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(8) VALUE "CABCACAD".
       01  N PIC 9 VALUE 0.
       01  E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT S TALLYING N FOR ALL "A" "B" LEADING "C".
           MOVE N TO E.
           DISPLAY "T1 " E.
           MOVE 0 TO N.
           INSPECT S TALLYING N FOR LEADING "C" "D" ALL "A".
           MOVE N TO E.
           DISPLAY "T2 " E.
           INSPECT S REPLACING ALL "A" BY "1" "B" BY "2"
                               LEADING "C" BY "3".
           DISPLAY "R1 " S.
           MOVE "CABCACAD" TO S.
           INSPECT S REPLACING LEADING "C" BY "3" "D" BY "4"
                               ALL "A" BY "1".
           DISPLAY "R2 " S.
           STOP RUN.
