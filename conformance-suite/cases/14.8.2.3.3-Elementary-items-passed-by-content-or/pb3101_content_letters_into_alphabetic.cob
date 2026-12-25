*>--- conformance-case
*> id: pb3101_content_letters_into_alphabetic
*> rules: [GR-14.8.2.3.3-L2.2, 2014-SR-14.8.1.2.2-L2.2, 2002-SR-14.7.1.2.2-L2.2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.8.2.3.3 2) d) (§2014:14.8.1.2.2, §2002:14.7.1.2.2): "Otherwise, the conformance rules are the same as for a MOVE
*> statement with the argument as the sending operand and the corresponding formal parameter as the receiving operand." The
*> MOVE of an alphanumeric literal to an alphabetic item is valid, so the formal parameter holds the letters.
*> The control of pb3101-content-zero-into-alphabetic.
IDENTIFICATION DIVISION.
PROGRAM-ID. N3101L.
PROCEDURE DIVISION.
MAIN-P.
    CALL "N3101LA" AS NESTED USING BY CONTENT "ABCD"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. N3101LA.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC A(4).
PROCEDURE DIVISION USING A.
P1.
    DISPLAY A
    GOBACK.
END PROGRAM N3101LA.
END PROGRAM N3101L.
