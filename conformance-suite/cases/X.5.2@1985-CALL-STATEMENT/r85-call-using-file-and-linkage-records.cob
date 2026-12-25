      *>--- conformance-case
      *> id: r85-call-using-file-and-linkage-records
      *> rules: [1985-SR-X.5.2.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.3 SR3: "Each of the operands in the USING phrase
      *> must have been defined as a data item in the File Section,
      *> Working-Storage Section, Communication Section, or Linkage
      *> Section, and must be a level 01 data item, a level 77 data item,
      *> or an elementary data item."
      *> The operands are a record of the File Section, a level 77 item,
      *> and a level 01 item of the Linkage Section that the called
      *> program passes on. Each called program shows what it was given
      *> and changes it. Fails if one of the three is refused or is not
      *> the item the called program refers to.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ECUF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "R7ECUF.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       77  W77 PIC X(4) VALUE "SEVN".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "FILE" TO F-REC.
           CALL "R7ECUFS" USING F-REC.
           DISPLAY "FILE RECORD " F-REC.
           WRITE F-REC.
           CLOSE F.
           CALL "R7ECUFS" USING W77.
           DISPLAY "LEVEL 77 " W77.
           CALL "R7ECUFM" USING W77.
           DISPLAY "LEVEL 77 " W77.
           STOP RUN.
       END PROGRAM R7ECUF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ECUFM.
       DATA DIVISION.
       LINKAGE SECTION.
       01  M PIC X(4).
       PROCEDURE DIVISION USING M.
       P1.
           MOVE "LINK" TO M.
           CALL "R7ECUFS" USING M.
           DISPLAY "LINKAGE ITEM " M.
           MOVE "LAST" TO M.
       P2.
           EXIT PROGRAM.
       END PROGRAM R7ECUFM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ECUFS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(4).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "GIVEN " L.
           MOVE "BACK" TO L.
       P2.
           EXIT PROGRAM.
       END PROGRAM R7ECUFS.
