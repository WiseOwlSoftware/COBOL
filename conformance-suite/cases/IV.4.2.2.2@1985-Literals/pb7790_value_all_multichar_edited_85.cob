      *>--- conformance-case
      *> id: pb7790_value_all_multichar_edited_85
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2, 1985-GR-IV.4.2.2.2.3-L2.1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.3 SRL3.2: "Associating the figurative constant
      *> ALL literal where the length of the literal is greater than one
      *> with a data item that is numeric or numeric edited is an
      *> obsolete feature in Standard COBOL", so it is legal at 85, in a
      *> VALUE clause too. §1985:IV.4.2.2.2.3 GRL2.1 repeats the string
      *> over the character positions of the item and truncates it from
      *> the right: four positions of "12" are 1212 and five of "123"
      *> are 12312. The initial value is not edited, and a condition-name's
      *> literal is compared the same way.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7790J.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC ZZ99 VALUE ALL "12".
           88 A-IS-SAME VALUE ALL "12".
           88 A-IS-OTHER VALUE ALL "21".
       01  B PIC ZZZ99 VALUE ALL "123".
       01  T.
           05 E PIC ZZ99 OCCURS 2 VALUE ALL "12".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A.
           DISPLAY B.
           DISPLAY T.
           IF A-IS-SAME DISPLAY "SAME" ELSE DISPLAY "DIFFERENT".
           IF A-IS-OTHER DISPLAY "OTHER" ELSE DISPLAY "NOT OTHER".
           STOP RUN.
