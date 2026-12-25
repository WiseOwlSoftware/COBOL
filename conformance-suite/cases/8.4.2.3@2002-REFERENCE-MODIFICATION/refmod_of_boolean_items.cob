      *>--- conformance-case
      *> id: refmod_of_boolean_items
      *> rules: [2002-GR-8.4.2.3.3-1, 2014-GR-8.4.2.3.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.3.3 GR1 and §2014:8.4.2.3.3 GR1: "Leftmost-
      *> position represents a boolean position, alphanumeric
      *> position, or national position when identifier-1 references
      *> a boolean, alphanumeric, or national data item,
      *> respectively."
      *> BD is 1 0 1 1 0 0: the three booleans from the third are
      *> 110.
      *> BB is 1 1 0 1 0 0 1 0 1 1 1 0, one bit each: the four from
      *> the eighth are 0111, and those from the ninth to the end
      *> 1110. A position that counted bytes would lie outside BB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFBOO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BD PIC 1(6) USAGE DISPLAY VALUE B"101100".
       01 BB PIC 1(12) USAGE BIT VALUE B"110100101110".
       01 P PIC 99 VALUE 8.
       01 X3 PIC X(3).
       01 X4 PIC X(4).
       PROCEDURE DIVISION.
       M-P.
           MOVE BD (3:3) TO X3
           DISPLAY X3
           MOVE BB (P:4) TO X4
           DISPLAY X4
           IF BB (9:) = B"1110"
               DISPLAY "LAST FOUR"
           ELSE
               DISPLAY "OTHER"
           END-IF
           STOP RUN.
