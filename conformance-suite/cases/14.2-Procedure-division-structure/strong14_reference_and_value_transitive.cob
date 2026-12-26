      *>--- conformance-case
      *> id: strong14_reference_and_value_transitive
      *> rules: [GR-14.2.3-4, 2014-GR-14.2.3-4, 2002-GR-14.1.3-4,
      *>    FMT-14.2.1, 2002-FMT-14.1.1, 2014-FMT-14.2.1,
      *>    2002-GR-14.8.4.3-9, 2014-GR-14.9.4.3-9, GR-14.9.4.4-9]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:14.2.3 GR4 (§2014:14.2.3 GR4, §2002:14.1.3 GR4): "Both the
      *> BY REFERENCE and the BY VALUE phrases are transitive across the
      *> parameters that follow them until another BY REFERENCE or BY
      *> VALUE phrase is encountered."
      *> S14RVTA: P1 and P2 are values, P3 and P4 references, P5 and P6
      *> values; each gets 5 more. Only the third and the fourth argument
      *> change: 3 to 8, 4 to 9. If BY VALUE held for P1 alone, B would
      *> become 7 (or be refused by value); if BY REFERENCE held for P3
      *> alone, D would stay 4.
      *> S14RVTB: "If neither the BY REFERENCE nor the BY VALUE phrase is
      *> specified prior to the first parameter, the BY REFERENCE phrase
      *> is assumed": 1 and 2 become 6 and 7, the value 3 stays.
      *> S14RVTC writes VALUE and REFERENCE without the optional word
      *> BY: the value 1 stays, the reference 2 becomes 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RVTM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "123412".
          05 A PIC 9.
          05 B PIC 9.
          05 C PIC 9.
          05 D PIC 9.
          05 E PIC 9.
          05 F PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14RVTA" AS NESTED USING BY VALUE A B
               BY REFERENCE C D BY VALUE E F
           DISPLAY "FIRST  " G
           MOVE "123412" TO G
           CALL "S14RVTB" AS NESTED USING A B BY VALUE C
           DISPLAY "SECOND " G
           MOVE "123412" TO G
           CALL "S14RVTC" AS NESTED USING BY VALUE A BY REFERENCE B
           DISPLAY "THIRD  " G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RVTA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC 9.
       01 P2 PIC 9.
       01 P3 PIC 9.
       01 P4 PIC 9.
       01 P5 PIC 9.
       01 P6 PIC 9.
       PROCEDURE DIVISION USING BY VALUE P1 P2 BY REFERENCE P3 P4
           BY VALUE P5 P6.
       SUB-P.
           ADD 5 TO P1 P2 P3 P4 P5 P6
           GOBACK.
       END PROGRAM S14RVTA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RVTB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC 9.
       01 P2 PIC 9.
       01 P3 PIC 9.
       PROCEDURE DIVISION USING P1 P2 BY VALUE P3.
       SUB-P.
           ADD 5 TO P1 P2 P3
           GOBACK.
       END PROGRAM S14RVTB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RVTC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC 9.
       01 P2 PIC 9.
       PROCEDURE DIVISION USING VALUE P1 REFERENCE P2.
       SUB-P.
           ADD 5 TO P1 P2
           GOBACK.
       END PROGRAM S14RVTC.
       END PROGRAM S14RVTM.
