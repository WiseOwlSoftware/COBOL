      *>--- conformance-case
      *> id: 2002-SR-14_8_30_2-2
      *> rules: [2002-SR-14.8.30.2-2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: release-from-own-record-area-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.30.2 SR2: "Record-name-1 and identifier-1 shall not
      *> reference the same storage area." FROM names the record itself.
      *> The control names an item of the working-storage section.
      *> Fails if the rule is applied to another record of the file
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD SORT-FILE.
       01 SORT-REC.
          05 SORT-KEY PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(10) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           STOP RUN.
       IN-PROC.
<<         RELEASE SORT-REC FROM SORT-REC.
       OUT-PROC.
           RETURN SORT-FILE AT END CONTINUE END-RETURN.
