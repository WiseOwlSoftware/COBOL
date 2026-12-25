      *>--- conformance-case
      *> id: merge_using_files_closed_after_the_output_procedure_85
      *> rules: [1985-GR-XI.4.1.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.4 GR7c: the processing of a USING file is
      *> terminated "as if a CLOSE statement without optional phrases
      *> had been executed. If an output procedure is specified, this
      *> termination is not performed until after control passes the
      *> last statement in the output procedure."
      *> The records of the two files are read by the MERGE as if by
      *> READ statements with the AT END phrase (GR7b), the last of which
      *> meets the end of the file: the FILE STATUS items hold 10. They
      *> still do after the last RETURN of the output procedure, because
      *> no CLOSE has been executed. After the MERGE statement each file
      *> is closed: 00.
      *> Fails if the files are read to the end and closed before the
      *> output procedure is executed (IN 00 00).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGCLAF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "MRGCLAFA.DAT"
               FILE STATUS IS FA-ST.
           SELECT FB ASSIGN TO "MRGCLAFB.DAT"
               FILE STATUS IS FB-ST.
           SELECT MRG ASSIGN TO "MRGCLAFM.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FA-REC PIC 99.
       FD  FB.
       01  FB-REC PIC 99.
       SD  MRG.
       01  MRG-REC.
           05  MRG-K PIC 99.
       WORKING-STORAGE SECTION.
       01  FA-ST PIC XX VALUE "ZZ".
       01  FB-ST PIC XX VALUE "ZZ".
       01  AT-THE-END PIC X VALUE "N".
       01  SHOWN PIC Z9.
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT FA.
           MOVE 11 TO FA-REC.
           WRITE FA-REC.
           MOVE 13 TO FA-REC.
           WRITE FA-REC.
           CLOSE FA.
           OPEN OUTPUT FB.
           MOVE 12 TO FB-REC.
           WRITE FB-REC.
           MOVE 14 TO FB-REC.
           WRITE FB-REC.
           CLOSE FB.
           MERGE MRG ON ASCENDING KEY MRG-K
               USING FA FB
               OUTPUT PROCEDURE IS COLLECT.
           DISPLAY "AFTER " FA-ST " " FB-ST.
           STOP RUN.
       COLLECT SECTION.
       COLLECT-1.
           PERFORM TAKE-ONE UNTIL AT-THE-END = "Y".
           DISPLAY "IN    " FA-ST " " FB-ST.
           GO TO COLLECT-END.
       TAKE-ONE.
           RETURN MRG AT END MOVE "Y" TO AT-THE-END.
           IF AT-THE-END = "N"
               MOVE MRG-K TO SHOWN
               DISPLAY "REC   " SHOWN.
       COLLECT-END.
           EXIT.
