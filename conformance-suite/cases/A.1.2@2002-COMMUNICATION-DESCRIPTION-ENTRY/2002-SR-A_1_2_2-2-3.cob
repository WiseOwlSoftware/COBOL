*>--- conformance-case
*> id: 2002-SR-A_1_2_2-2-3
*> rules: [2002-SR-A.1.2.2-2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.2 SR2: "Within a single program, the INITIAL clause may be specified in only one CD entry. The INITIAL
*> clause shall not be used in a program that specifies the USING phrase of the procedure division header." A refusal:
*> two entries of one program, an input entry and an input-output entry, have the INITIAL clause. A compiler that
*> accepts the second fails.
IDENTIFICATION DIVISION.
PROGRAM-ID. CDTWOINI.
DATA DIVISION.
COMMUNICATION SECTION.
CD  CD-A FOR INITIAL INPUT
    STATUS KEY IS A-STAT.
CD  CD-B FOR INITIAL I-O
    STATUS KEY IS B-STAT.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
