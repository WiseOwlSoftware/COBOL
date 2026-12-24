      *>--- conformance-case
      *> id: pb7235-group-class-standard-float-subordinate
      *> rules: [GR-13.18.11.4-2, GR-13.18.11.4-3, GR-13.18.11.4-4]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-46, A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.11.4 GR4 applies GR2 and GR3 to each subordinate
      *> elementary item of the group. A FLOAT-BINARY-64 item holds no
      *> characters; NUMERIC over it is the class condition over the item
      *> (§2023:8.8.4.4.4 GR3 n) 1. b.: true only for a finite value;
      *> docs/conformance/3, D-VALIDATE-CLASS-NON-CHARACTER). Stage one
      *> checks compatibility with the USAGE clause by that same test.
      *>   G CLASS NUMERIC over G-F FLOAT-BINARY-64
      *> Expected, case by case:
      *>  1 G-F holds a NaN (every byte X"FF", a NaN in either byte
      *>    order): not finite, so FORMAT, and no content check (GR2).
      *>  2 G-F 1.5: finite: nothing raised.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235GF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  G         CLASS IS NUMERIC.
               10  G-F   USAGE FLOAT-BINARY-64.
           05  GW        REDEFINES G PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "  EC-VALIDATE-FORMAT".
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 G-F NaN"
           MOVE ALL X"FF" TO GW
           VALIDATE G
           DISPLAY "2 G-F finite"
           MOVE 1.5 TO G-F
           VALIDATE G
           DISPLAY "done"
           STOP RUN.
