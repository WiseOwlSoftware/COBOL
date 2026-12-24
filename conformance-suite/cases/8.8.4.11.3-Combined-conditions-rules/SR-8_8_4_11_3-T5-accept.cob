      *>--- conformance-case
      *> id: SR-8_8_4_11_3-T5-accept
      *> rules: [SR-8.8.4.11.3-T5.1, SR-8.8.4.11.3-T5.2,
      *>     SR-8.8.4.11.3-T5.3, SR-8.8.4.11.3-T5.4, SR-8.8.4.11.3-T5.5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.11.3. The permitted pairs of Table 5, XOR included.
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
      *> Fails if a pair of elements that Table 5 permits is refused,
      *> or a permitted pair is read with another meaning.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TBL5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
      *> simple first and last; XOR, OR, AND between simple-conditions
           IF X = 1 XOR X = 2 AND X = 1 OR X = 3
               DISPLAY "1T" ELSE DISPLAY "1F" END-IF
      *> NOT first; NOT after XOR, OR, AND
           IF NOT X = 1 XOR NOT X = 2 AND NOT X = 3 OR NOT X = 1
               DISPLAY "2T" ELSE DISPLAY "2F" END-IF
      *> ( first, ( after (, NOT after (, ( after NOT, ) after )
           IF ((NOT X = 1) OR NOT (X = 2))
               DISPLAY "3T" ELSE DISPLAY "3F" END-IF
      *> ( after XOR, OR, AND; XOR, OR, AND after )
           IF (X = 1) EXCLUSIVE-OR (X = 1) AND (X = 1) OR (X = 2)
               DISPLAY "4T" ELSE DISPLAY "4F" END-IF
      *> NOT ( with a following ) AND
           IF NOT (NOT (X = 1 XOR X = 1)) AND X = 1
               DISPLAY "5T" ELSE DISPLAY "5F" END-IF
           STOP RUN.
