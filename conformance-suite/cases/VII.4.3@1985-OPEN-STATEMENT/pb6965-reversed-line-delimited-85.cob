      *>--- conformance-case
      *> id: pb6965-reversed-line-delimited-85
      *> rules: [1985-GR-VII.2.8.4-3, 1985-SR-VII.4.3.3-1, 1985-GR-VII.4.3.4-10]
      *> accept: [85]
      *> requires: [open-reversed-removed-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6965 - each citation checked with cite.py --check: OK.
      *> §1985:VII.2.8.4 GR3: the RECORD DELIMITER implementor-name chooses
      *> "the method used for determining the length of a variable length
      *> record", and GR1: "Any method used will not be reflected in the
      *> record area or the record size". ORGANIZATION is unwritten, so LW
      *> is a sequential file and §1985:VII.4.3.3 SR1 admits REVERSED: "The
      *> REVERSED phrase can only be used with sequential files". This
      *> implementation's line-delimited medium positions no record by its
      *> ordinal, so it cannot deliver the records in reversed order, and
      *> §1985:VII.4.3.4 GR10 applies: the phrase "will be ignored if they
      *> do not apply to the storage medium". The OPEN succeeds and the
      *> READs deliver the records in the order written, then at end.
      *> kb/Work PB6965: NOT PORTABLE. Whether REVERSED applies is
      *> decided by the storage medium, the implementor's choice, so the
      *> order expected here is this implementation's alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6965A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LW ASSIGN TO "pb6965.dat"
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  LW RECORD IS VARYING IN SIZE FROM 2 TO 9 CHARACTERS.
       01  LW-REC PIC X(9).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT LW
           MOVE "AA" TO LW-REC
           WRITE LW-REC
           MOVE "BBBB" TO LW-REC
           WRITE LW-REC
           MOVE "CCCCCC" TO LW-REC
           WRITE LW-REC
           CLOSE LW
           OPEN INPUT LW REVERSED
           DISPLAY "OPEN " FS
           READ LW AT END DISPLAY "END" END-READ
           DISPLAY "1 " FS " [" LW-REC "]"
           READ LW AT END DISPLAY "END" END-READ
           DISPLAY "2 " FS " [" LW-REC "]"
           READ LW AT END DISPLAY "END" END-READ
           DISPLAY "3 " FS " [" LW-REC "]"
           READ LW AT END DISPLAY "END" END-READ
           DISPLAY "4 " FS
           CLOSE LW
           STOP RUN.
