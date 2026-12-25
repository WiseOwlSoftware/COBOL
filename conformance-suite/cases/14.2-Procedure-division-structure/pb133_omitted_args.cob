*>--- conformance-case
*> id: pb133_omitted_args
*> rules: [GR-14.2.3-3, SR-14.9.4.3-24, GR-14.9.4.4-11, GR-14.9.4.4-12,
*>    FMT-8.8.4.8.2, 2014-GR-8.8.4.1.7.3-1, 2014-GR-14.2.3-3,
*>    2014-SR-14.9.4.2-24, 2014-GR-14.9.4.3-11, 2014-GR-14.9.4.3-12,
*>    SR-14.8.2.1-p1, 2014-FMT-14.2.1, GR-8.8.4.8.4-1, 2002-FMT-14.1.1,
*>    FMT-14.2.1, FMT-14.9.4.2, 2002-GR-14.8.4.3-11, 2002-SR-14.7.1-p1,
*>    2014-SR-14.8.1-p1, 2002-GR-8.8.4.1.7.3-1, 2002-GR-14.1.3-3,
*>    2002-SR-14.8.4.2-21]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB133 wave C - the OMITTED-argument facility whole (ISO 14.9.4.4 GR11, 8.8.4.8, 14.2.2
      *> OPTIONAL, 14.8.2.1 trailing omission): the written OMITTED (B-OMITTED), the TRAILING omission
      *> (C-OMITTED - two arguments against three formals, the third OPTIONAL), and the present argument's
      *> NOT OMITTED reading its value (A=0005). The second CALL leaves both trailing OPTIONAL formals off the list
      *> (§2023:14.8.2.1), with the same three lines. All three presence answers ride the ONE null-carrier law.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OM1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING W-A OMITTED
           CALL "S1" AS NESTED USING W-A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L-A-E PIC ZZZ9.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-C PIC 9(4).
       PROCEDURE DIVISION USING L-A OPTIONAL L-B OPTIONAL L-C.
       P.
           IF L-B IS OMITTED DISPLAY "B-OMITTED" END-IF
           IF L-C IS OMITTED DISPLAY "C-OMITTED" END-IF
           IF L-A IS NOT OMITTED
           MOVE L-A TO L-A-E
           DISPLAY "A=" L-A-E END-IF
           GOBACK.
       END PROGRAM S1.
       END PROGRAM OM1.
