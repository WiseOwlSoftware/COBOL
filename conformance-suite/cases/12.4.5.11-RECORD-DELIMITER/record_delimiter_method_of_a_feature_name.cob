      *>--- conformance-case
      *> id: record_delimiter_method_of_a_feature_name
      *> rules: [GR-12.4.5.11.4-4, GR-12.4.5.11.4-6,
      *>    2014-GR-12.4.4.10.3-4, 2014-GR-12.4.4.10.3-6,
      *>    2002-GR-12.3.4.11.3-4, 2002-GR-12.3.4.11.3-6,
      *>    FMT-13.16.2]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.11.4 GR4: "If feature-name-1 is specified, the
      *> method used for determining the length of a variable-length
      *> record is that associated with feature-name-1 by the
      *> implementor", and GR6: "At the time of a successful execution
      *> of an OPEN statement, the record delimiter is the one
      *> specified in the RECORD DELIMITER clause in the file control
      *> entry associated with the file-name specified in the OPEN
      *> statement" (§2014:12.4.4.10.3 and §2002:12.3.4.11.3 GR4 and
      *> GR6 likewise).
      *> Three file control entries name one physical file. MADE and
      *> ALIKE write the same feature-name, so they have the same
      *> method, whatever it is: ALIKE opens the file with 00 and reads
      *> the records MADE wrote, of 3, 8 and 5 characters. PLAIN has no
      *> clause, and the harness promises a feature-name whose method
      *> is not the one of an entry without the clause: PLAIN does not
      *> get those records. How it fails is the implementor's (its OPEN
      *> or a READ is unsuccessful, or the records differ), so one line
      *> stands for each way.
      *> Fails if the clause has no effect, or if an OPEN takes the
      *> delimiter of another entry of the file or the default.
      *> The statuses PLAIN gets may be critical: its USE procedure
      *> ends with RESUME, so what follows is not left to the
      *> implementor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDMETHOD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MADE ASSIGN TO "RDMETHOD.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS W-ST
               RECORD DELIMITER IS SUITE-RECORD-DELIMITER.
           SELECT PLAIN ASSIGN TO "RDMETHOD.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS W-ST.
           SELECT ALIKE ASSIGN TO "RDMETHOD.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS W-ST
               RECORD DELIMITER IS SUITE-RECORD-DELIMITER.
       DATA DIVISION.
       FILE SECTION.
       FD  MADE RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
           DEPENDING ON REC-SIZE.
       01  MADE-REC PIC X(8).
       FD  PLAIN RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
           DEPENDING ON REC-SIZE.
       01  PLAIN-REC PIC X(8).
       FD  ALIKE RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
           DEPENDING ON REC-SIZE.
       01  ALIKE-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  W-ST     PIC XX.
       01  REC-SIZE PIC 99.
       01  SIZE-E   PIC Z9.
       01  N        PIC 9.
       01  ALIKE-N  PIC 9 VALUE 0.
       01  WRITTEN-LIST.
           05  PIC X(10) VALUE "03ABC".
           05  PIC X(10) VALUE "08ABCDEFGH".
           05  PIC X(10) VALUE "05VWXYZ".
       01  REDEFINES WRITTEN-LIST.
           05  WRITTEN OCCURS 3 TIMES.
               10  WRITTEN-SIZE PIC 99.
               10  WRITTEN-REC  PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       PLAIN-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON PLAIN.
       PLAIN-USE-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT MADE
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 3
               MOVE WRITTEN-SIZE (N) TO REC-SIZE
               MOVE WRITTEN-REC (N) TO MADE-REC
               WRITE MADE-REC
           END-PERFORM
           CLOSE MADE
           OPEN INPUT ALIKE
           DISPLAY "ALIKE OPEN " W-ST
           PERFORM 3 TIMES
               READ ALIKE
                   AT END DISPLAY "NO RECORD"
                   NOT AT END
                       MOVE REC-SIZE TO SIZE-E
                       DISPLAY SIZE-E " [" ALIKE-REC (1:REC-SIZE) "]"
               END-READ
           END-PERFORM
           CLOSE ALIKE
           OPEN INPUT PLAIN
           IF W-ST = "00"
               PERFORM VARYING N FROM 1 BY 1 UNTIL N > 3
                   MOVE "99" TO W-ST
                   MOVE 0 TO REC-SIZE
                   READ PLAIN
                   IF W-ST = "00" AND REC-SIZE = WRITTEN-SIZE (N)
                       IF PLAIN-REC (1:REC-SIZE) =
                           WRITTEN-REC (N) (1:REC-SIZE)
                           ADD 1 TO ALIKE-N
                       END-IF
                   END-IF
               END-PERFORM
           END-IF
           IF ALIKE-N = 3
               DISPLAY "PLAIN: THE SAME RECORDS"
           ELSE
               DISPLAY "PLAIN: NOT THE SAME RECORDS"
           END-IF
           STOP RUN.
