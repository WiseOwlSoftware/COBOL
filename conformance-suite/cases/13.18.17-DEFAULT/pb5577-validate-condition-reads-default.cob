      *>--- conformance-case
      *> id: pb5577-validate-condition-reads-default
      *> rules: [GR-13.18.17.4-1, GR-13.18.17.4-3, GR-13.18.63.4-27,
      *>    GR-13.18.31.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.4 GR1 (§2002:13.16.16.3 GR1): where stage
      *> one establishes a default value for an item, "any subsequent
      *> reference to that data item during the execution of the
      *> current VALIDATE statement uses the default value rather than
      *> the actual content of the item". The WHEN phrase of a
      *> content-validation entry (§2023:13.18.63.4 GR27, stage three)
      *> and the INVALID clause (§2023:13.18.31.4 GR3, stage four) are
      *> evaluated after stage one, so they read the default:
      *>   - QTY's DEFAULT clause gives 10; LIM has none, so its default
      *>     is the implicit INITIALIZE value, zero (GR3);
      *>   - a default is established for an item invalid on format,
      *>     and for a display item that contains all spaces (GR1 a).
      *> Run 1: every item valid, no default; nothing is raised.
      *> Run 2: QTY "AB" is invalid on format and reads as 10: the
      *>   condition-name QTY-TEN is true (FLAG invalid on relation)
      *>   and KIND's VALID entry applies, so "B" is invalid on content.
      *> Run 3: LIM "XX" is invalid on format and reads as 00:
      *>   LIM (1:1) is "0", so LEAD is invalid on relation; QTY 00 is
      *>   not greater than 00, so TAG is valid.
      *> Run 4: QTY "AB" reads as 10 and LIM is 05, so QTY > LIM is
      *>   true (TAG), as is QTY-TEN (FLAG); KIND "A" is valid.
      *> Run 5: CODE contains all spaces and reads as its DEFAULT "D",
      *>   so TAG2 is invalid on relation; a space is valid on format.
      *> The exceptions are raised in the order format, content,
      *> relation (§2023:14.9.50.4 GR6e), and the first one raised
      *> alone selects a declarative (§2023:14.9.49.4 GR11), so the
      *> output shows the first condition of each run.
      *> COBOL 2002 selects one USE procedure per VALIDATE: "The
      *> exception condition that is used to determine which USE
      *> statement to select is the first one that occurs in the
      *> order of evaluation of the statement" (§2002:14.8.45.3 GR11),
      *> and stage five sets format, then content, then relation
      *> (§2002:14.8.46.3 GR6). So at 2002 runs 2, 3 and 4 show only
      *> EC-VALIDATE-FORMAT and run 5 only EC-VALIDATE-RELATION
      *> (pb5577-validate-condition-reads-default.2002.out).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  QTY       PIC 99 DEFAULT 10.
               88  QTY-TEN VALUE 10.
           05  LIM       PIC 99.
           05  TAG       PIC X INVALID WHEN QTY > LIM.
           05  FLAG      PIC X INVALID WHEN QTY-TEN.
           05  LEAD      PIC X INVALID WHEN LIM (1:1) = "0".
           05  KIND      PIC X.
               88  VALUE "A" VALID WHEN QTY = 10.
           05  CODE-1    PIC X DEFAULT "D".
           05  TAG2      PIC X INVALID WHEN CODE-1 = "D".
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
       D-RELATION SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R.
           DISPLAY "  EC-VALIDATE-RELATION".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 valid"
           MOVE "0520TFLACT" TO REC
           VALIDATE REC
           DISPLAY "2 QTY not numeric, KIND B"
           MOVE "AB20TFLBCT" TO REC
           VALIDATE REC
           DISPLAY "3 LIM not numeric"
           MOVE "00XXTFLACT" TO REC
           VALIDATE REC
           DISPLAY "4 QTY not numeric, LIM 05"
           MOVE "AB05TFLACT" TO REC
           VALIDATE REC
           DISPLAY "5 CODE-1 spaces"
           MOVE "0520TFLA T" TO REC
           VALIDATE REC
           STOP RUN.
