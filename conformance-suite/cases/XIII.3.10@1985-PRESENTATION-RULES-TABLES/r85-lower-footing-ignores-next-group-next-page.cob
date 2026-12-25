      *>--- conformance-case
      *> id: r85-lower-footing-ignores-next-group-next-page
      *> rules: [1985-GR-XIII.3.10.8-6]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.8 GR6 c: "if the control footing report group is
      *> not associated with the highest level at which the report writer
      *> control system (RWCS) detected a control break, then the final
      *> LINE-COUNTER setting is the line number on which the final print
      *> line of the control footing report group was presented."
      *> CF-MIN has NEXT GROUP NEXT PAGE. The first break is at KMIN, the
      *> highest level is CF-MIN's: the next detail is on page 2. The
      *> second break is at KMAJ, so CF-MIN is below the highest level:
      *> LINE-COUNTER stays at its line, 7, and CF-MAJ is on line 8 of
      *> the same page. Fails if CF-MAJ is on the next page.
      *> The procedure of CF-MAJ shows LINE-COUNTER before CF-MAJ is
      *> placed; the line after the last GENERATE shows where its detail
      *> is, after the footing on line 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ELFN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ELFN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  PG   PIC 9.
       01  PG-X REDEFINES PG PIC X.
       01  LN   PIC 99.
       01  LN-X REDEFINES LN PIC XX.
       01  KMAJ PIC X VALUE "A".
       01  KMIN PIC X VALUE "1".
       REPORT SECTION.
       RD  R1 CONTROLS ARE KMAJ KMIN
               PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 5
               LAST DETAIL 17 FOOTING 18.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  CF-MIN TYPE CF KMIN LINE PLUS 1 NEXT GROUP NEXT PAGE.
           02  COLUMN 1 PIC X VALUE "M".
       01  CF-MAJ TYPE CF KMAJ LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "J".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
           USE BEFORE REPORTING CF-MAJ.
       U1-P.
           MOVE PAGE-COUNTER TO PG.
           MOVE LINE-COUNTER TO LN.
           DISPLAY "CF-MAJ FROM PAGE " PG-X " LINE " LN-X.
       END DECLARATIVES.
       MAIN-S SECTION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE PAGE-COUNTER TO PG.
           MOVE LINE-COUNTER TO LN.
           DISPLAY "DETAIL 1 PAGE " PG-X " LINE " LN-X.
           MOVE "2" TO KMIN.
           GENERATE DE-1.
           MOVE PAGE-COUNTER TO PG.
           MOVE LINE-COUNTER TO LN.
           DISPLAY "DETAIL 2 PAGE " PG-X " LINE " LN-X.
           GENERATE DE-1.
           MOVE "B" TO KMAJ.
           GENERATE DE-1.
           MOVE PAGE-COUNTER TO PG.
           MOVE LINE-COUNTER TO LN.
           DISPLAY "DETAIL 4 PAGE " PG-X " LINE " LN-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
