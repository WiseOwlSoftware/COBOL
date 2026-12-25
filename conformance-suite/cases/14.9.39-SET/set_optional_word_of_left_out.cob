      *>--- conformance-case
      *> id: set_optional_word_of_left_out
      *> rules: [FMT-14.9.39.2]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.2: OF is an optional word of ADDRESS OF (format
      *> 7), CONTENT OF (format 15) and SIZE OF (format 16), and of the
      *> data-address-identifier (§2023:8.4.3.11.2). B takes the address
      *> of A, so it shows the content of A; the value of a PIC 99 item
      *> farthest from zero is 99; D gets the length 3. Fails if OF is
      *> demanded.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETNOOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 P USAGE POINTER.
       01 N PIC 99 VALUE 0.
       01 D PIC X DYNAMIC LENGTH LIMIT IS 8.
       LINKAGE SECTION.
       01 B PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ADDRESS A
           SET ADDRESS B TO P
           DISPLAY "B=" B
           SET CONTENT N TO FARTHEST-FROM-ZERO
           DISPLAY "N=" N (1:2)
           MOVE "VWXYZ" TO D
           SET SIZE D TO 3
           DISPLAY "D=[" D "]"
           STOP RUN.
