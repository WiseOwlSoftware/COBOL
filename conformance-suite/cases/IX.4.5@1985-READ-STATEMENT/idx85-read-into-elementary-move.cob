      *>--- conformance-case
      *> id: idx85-read-into-elementary-move
      *> rules: [1985-GR-IX.4.5.4-7, 1985-GR-IX.4.5.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.4 GR7a: the INTO phrase may be specified "If only
      *> one record description is subordinate to the file description
      *> entry", whatever the category of the receiving item. GR8b: the
      *> current record is moved "according to the rules for the MOVE
      *> statement without the CORRESPONDING phrase". The one record of
      *> X is an alphanumeric elementary item with the content 0042, W
      *> is numeric: the move is an elementary one, and W has the value
      *> 42. A compiler that applies GR7b to every indexed file refuses
      *> the READ. One that makes the move a group move leaves 0042 and
      *> two spaces in W, and the edited item does not show 42.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3IRE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "A3IRE.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XR.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  XR PIC X(4).
       WORKING-STORAGE SECTION.
       01  W PIC 9(6).
       01  WE PIC ZZZZZ9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT X.
           MOVE "0042" TO XR.
           WRITE XR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE X.
           OPEN INPUT X.
           MOVE 111111 TO W.
           READ X INTO W AT END DISPLAY "NONE".
           MOVE W TO WE.
           DISPLAY "(" WE ")".
           CLOSE X.
           STOP RUN.
