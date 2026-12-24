      *>--- conformance-case
      *> id: suite14_directive_words_as_names
      *> rules: [2014-SR-8.12-p1]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:8.12: "The following words are reserved in compiler
      *> directives:" and in them only. The words of that table that
      *> are neither in the list of reserved words (§2014:8.9) nor
      *> context-sensitive (§2014:8.10) are data-names here. Word n
      *> receives n, and the group then holds the numbers in order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W3FE5547.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ALL-WORDS.
           05  CALL-CONVENTION PIC X(3).
           05  CHECKING PIC X(3).
           05  COBOL PIC X(3).
           05  DE-EDITING PIC X(3).
           05  DEFINE PIC X(3).
           05  DEFINED PIC X(3).
           05  FIXED PIC X(3).
           05  FLAG-02 PIC X(3).
           05  FLAG-85 PIC X(3).
           05  FLAG-NATIVE-ARITHMETIC PIC X(3).
           05  FUNCTION-ARGUMENT PIC X(3).
           05  IMP PIC X(3).
           05  LEAP-SECOND PIC X(3).
           05  LISTING PIC X(3).
           05  LOCATION PIC X(3).
           05  MOVE-TO-SAME-NAME PIC X(3).
           05  NUMVAL PIC X(3).
           05  PARAMETER PIC X(3).
           05  PROPAGATE PIC X(3).
           05  TURN PIC X(3).
           05  ZERO-LENGTH PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO ALL-WORDS
           MOVE "01" TO CALL-CONVENTION
           MOVE "02" TO CHECKING
           MOVE "03" TO COBOL
           MOVE "04" TO DE-EDITING
           MOVE "05" TO DEFINE
           MOVE "06" TO DEFINED
           MOVE "07" TO FIXED
           MOVE "08" TO FLAG-02
           MOVE "09" TO FLAG-85
           MOVE "10" TO FLAG-NATIVE-ARITHMETIC
           MOVE "11" TO FUNCTION-ARGUMENT
           MOVE "12" TO IMP
           MOVE "13" TO LEAP-SECOND
           MOVE "14" TO LISTING
           MOVE "15" TO LOCATION
           MOVE "16" TO MOVE-TO-SAME-NAME
           MOVE "17" TO NUMVAL
           MOVE "18" TO PARAMETER
           MOVE "19" TO PROPAGATE
           MOVE "20" TO TURN
           MOVE "21" TO ZERO-LENGTH
           DISPLAY ALL-WORDS (1:42)
           DISPLAY ALL-WORDS (43:21)
           STOP RUN.
