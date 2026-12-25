      *>--- conformance-case
      *> id: file_status_of_a_contained_program
      *> rules: [GR-12.4.5.8.4-1, 2014-GR-12.4.4.7.3-1,
      *>    2002-GR-12.3.4.7.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.7.3 GR1 (§2002:12.3.4.7.3 GR1 the same), NOTE:
      *> "In the case where a file-name is global and data-name-1 is
      *> not, data-name-1 is updated by references to file-name in
      *> contained programs even though data-name-1 is a local name."
      *> §2023:12.4.5.8.4 GR1 has no NOTE and the same rule: the item
      *> is updated "when the I-O status associated with that file
      *> connector is updated as a result of an input-output
      *> statement".
      *> FSCPM describes the global file F and the local item FS. Its
      *> contained programs execute the input-output statements: FSCPW
      *> opens the file, writes a record and closes the file, status
      *> 00; FSCPR reads the record, and at the next READ statement
      *> there is none, status 10. FS holds XX before each CALL. FSCPR
      *> has an item FS of its own, which keeps YY.
      *> Fails if the item is updated only for the statements of the
      *> program that describes the file (XX), or if the item of that
      *> name in the contained program is updated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSCPM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FSCPM.DAT"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS GLOBAL.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "XX" TO FS
           CALL "FSCPW"
           DISPLAY "WRITTEN " FS
           MOVE "XX" TO FS
           CALL "FSCPR"
           DISPLAY "READ " FS
           CLOSE F
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSCPW.
       PROCEDURE DIVISION.
       SUB-P.
           OPEN OUTPUT F
           MOVE "ABCD" TO F-REC
           WRITE F-REC
           CLOSE F
           GOBACK.
       END PROGRAM FSCPW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSCPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FS PIC XX VALUE "YY".
       PROCEDURE DIVISION.
       SUB-P.
           OPEN INPUT F
           READ F AT END DISPLAY "NO RECORD" END-READ
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY "CONTAINED " FS
           GOBACK.
       END PROGRAM FSCPR.
       END PROGRAM FSCPM.
