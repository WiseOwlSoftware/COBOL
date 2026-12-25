*>--- conformance-case
*> id: pb3101-content-zero-into-alphabetic
*> rules: [GR-14.8.2.3.3-L2.2, 2014-SR-14.8.1.2.2-L2.2, 2002-SR-14.7.1.2.2-L2.2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the descriptions of the argument and the formal parameter are in the text"}
*> control: pb3101_content_letters_into_alphabetic
*> source-format: free
*>---
      *> kb/Work PB3101 - a figurative constant BY CONTENT takes 14.8.2.3.3 rule 2 d)'s MOVE, the WHOLE
      *> 14.9.25.3 question: SR6 "The figurative constant ZERO shall not be moved to an alphabetic data item",
      *> so ZERO into the PIC A(4) formal of a contained program activated with the NESTED phrase does not
      *> conform -> COBOL1688 naming SR6. The activation lanes asked Table 16 alone of a figurative, whose
      *> row the context chooses, and the program ran, storing "0000" in an alphabetic item.
      *> cite.py --check 14.9.25.3 "The figurative constant ZERO shall not be moved to an alphabetic data
      *>   item" -> OK 14.9.25.3 6)
      *> cite.py --check 14.8.2.3.3 "Otherwise, the conformance rules are the same as for a MOVE statement"
      *>   -> OK 14.8.2.3.3 2) d)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3101Z.
       PROCEDURE DIVISION.
           CALL "N3101ZA" AS NESTED USING BY CONTENT ZERO *> <<
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3101ZA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC A(4).
       PROCEDURE DIVISION USING A.
           DISPLAY A
           GOBACK.
       END PROGRAM N3101ZA.
       END PROGRAM N3101Z.
