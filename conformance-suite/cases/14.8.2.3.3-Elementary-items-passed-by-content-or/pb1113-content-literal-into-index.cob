*>--- conformance-case
*> id: pb1113-content-literal-into-index
*> rules: [GR-14.8.2.3.3-L2.2, 2014-SR-14.8.1.2.2-L2.2, 2002-SR-14.7.1.2.2-L2.2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the descriptions of the argument and the formal parameter are in the text"}
*> control: pb8202_group_and_index_by_content
*> source-format: free
*>---
      *> kb/Work PB1113 -- ISO 14.8.2.3.3 2) b): "If the formal parameter
      *> is an index data item, the conformance rules are the same as for
      *> a SET statement with the argument as the sending operand and the
      *> corresponding formal parameter as the receiving operand." SET
      *> Format 1 into a class-index item takes identifier-2 "of class
      *> index" (14.9.39.3 SR2) and refuses arithmetic-expression-1 (SR3),
      *> so the literal 3 does not conform -- COBOL1688; a PIC 9(4) item
      *> is pb1113-content-numeric-into-index. (Before the fix an index data item, which carries
      *> category numeric, took the COMPUTE arm and both ran.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1113K.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB1113L" AS NESTED USING BY CONTENT 3 *> <<
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1113L.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE INDEX.
       PROCEDURE DIVISION USING L.
           DISPLAY "IN-J"
           GOBACK.
       END PROGRAM PB1113L.
       END PROGRAM PB1113K.
