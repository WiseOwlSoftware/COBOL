      *>--- conformance-case
      *> id: float_binary_words_in_and_outside_their_contexts
      *> rules: [2014-SR-8.10-T1.21, 2014-SR-8.10-T1.26,
      *>    2014-SR-8.10-T1.27, SR-8.10-T2.1, SR-8.10-T2.7,
      *>    SR-8.10-T2.8]
      *> accept: {from: 2014}
      *> requires: [A.3-12, A.3-17, A.3-18]
      *> source-format: fixed
      *>---
      *> §2023:8.10 (§2014:8.10): "If a context-sensitive word is used
      *> where the context-sensitive word is permitted in the general
      *> format, the word is treated as a keyword; otherwise it is
      *> treated as a user-defined word".
      *> FLOAT-BINARY is a keyword in the OPTIONS paragraph, and
      *> HIGH-ORDER-LEFT and HIGH-ORDER-RIGHT are keywords in the
      *> FLOAT-BINARY clause and in the USAGE clause. In the data
      *> division and the procedure division of the same program they
      *> are the names of data items.
      *> As keywords they give the order of the bytes (§2023:11.9.8.3):
      *> the item without a phrase has the order that the FLOAT-BINARY
      *> clause says, so its four bytes are those of the item that
      *> writes the same phrase. 1 in binary32 is 3F800000, whose bytes
      *> differ in the two orders.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8FBW.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C8FBWL"
           CALL "C8FBWR"
           STOP RUN.
       END PROGRAM C8FBW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8FBWL.
       OPTIONS.
           FLOAT-BINARY DEFAULT IS HIGH-ORDER-LEFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FLOAT-BINARY PIC X(4) VALUE "NAME".
       01  HIGH-ORDER-LEFT PIC X(4) VALUE "NAME".
       01  G-NONE.
           05  V-NONE USAGE FLOAT-BINARY-32.
       01  G-LEFT.
           05  V-LEFT USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
       01  G-RIGHT.
           05  V-RIGHT USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO V-NONE V-LEFT V-RIGHT
           DISPLAY FLOAT-BINARY " " HIGH-ORDER-LEFT
           IF G-NONE = G-LEFT DISPLAY "LEFT" END-IF
           IF G-NONE = G-RIGHT DISPLAY "RIGHT" END-IF
           GOBACK.
       END PROGRAM C8FBWL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8FBWR.
       OPTIONS.
           FLOAT-BINARY DEFAULT IS HIGH-ORDER-RIGHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FLOAT-BINARY PIC X(4) VALUE "NAME".
       01  HIGH-ORDER-RIGHT PIC X(4) VALUE "NAME".
       01  G-NONE.
           05  V-NONE USAGE FLOAT-BINARY-32.
       01  G-LEFT.
           05  V-LEFT USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
       01  G-RIGHT.
           05  V-RIGHT USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO V-NONE V-LEFT V-RIGHT
           DISPLAY FLOAT-BINARY " " HIGH-ORDER-RIGHT
           IF G-NONE = G-LEFT DISPLAY "LEFT" END-IF
           IF G-NONE = G-RIGHT DISPLAY "RIGHT" END-IF
           GOBACK.
       END PROGRAM C8FBWR.
