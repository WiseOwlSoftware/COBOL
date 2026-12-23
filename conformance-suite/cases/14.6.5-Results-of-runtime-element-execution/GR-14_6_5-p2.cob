      *>--- conformance-case
      *> id: GR-14_6_5-p2
      *> rules: [GR-14.6.5-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.5 (GR-14.6.5-p2): "The result becomes available
      *> to the activating element after the activated element
      *> returns as follows: — If the ..."
      *> The result of the activation is placed where the rule names:
      *> the .out lines show it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP-F3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES PIC 9(3) VALUE 0.
       01  RES-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP-F3" RETURNING RES
           MOVE RES TO RES-E
           DISPLAY RES-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP-F3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R
           EXIT PROGRAM.
       END PROGRAM SUBP-F3.
       END PROGRAM MAINP-F3.
