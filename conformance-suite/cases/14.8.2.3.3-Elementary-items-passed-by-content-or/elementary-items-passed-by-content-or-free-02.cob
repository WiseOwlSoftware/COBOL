*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3755-invoke-content-low-value-numeric-edited-2023
*> rules: [GR-14.8.2.3.3-L2.2, SR-14.9.25.3-5]
*> portable: unverified
*>---
      *> kb/Work PB3755, the INVOKE lane of pb3755-call-content-high-value-numeric-edited-2023: 14.9.23.3 SR5 c) applies
      *> 14.8.2 to a method's arguments, so LOW-VALUE BY CONTENT into the PIC ZZ9 formal of a factory method conforms as
      *> MOVE LOW-VALUE TO <a numeric-edited item> does - valid through 2014, removed at 2023 (14.9.25.3 SR5; Annex E.2
      *> item 1 bullet 1) - and is COBOL0902 at 2023.
      *>   cite.py --check 14.9.23.3 "The rules for conformance as specified in 14.8.2, Parameters and 14.8.3,
      *>     Returning items apply" -> OK 14.9.23.3 5) c)
       IDENTIFICATION DIVISION.
       CLASS-ID. K3755I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K3755I.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 E PIC ZZ9.
       PROCEDURE DIVISION USING BY REFERENCE E.
           DISPLAY "ENTERED"
           GOBACK.
       END METHOD MN.
       END FACTORY.
       END CLASS K3755I.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3755I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K3755I.
       PROCEDURE DIVISION.
           INVOKE K3755I "MN" USING BY CONTENT LOW-VALUE
           STOP RUN.
       END PROGRAM P3755I.
*>--- test
*> id: pb3755_content_figurative_numeric_edited_formal
*> rules: [GR-14.8.2.3.3-L2.2, SR-14.9.25.3-5]
*> accept: [2002, 2014]
*> portable: unverified
*>---
      *> kb/Work PB3755 - a figurative constant BY CONTENT takes 14.8.2.3.3 rule 2 d)'s MOVE, the WHOLE 14.9.25.3
      *> question, so it is under the edition rows the written MOVE is under. HIGH-VALUE, LOW-VALUE and a non-digit
      *> ALL literal into a numeric-edited item were permitted through 2014 (14.9.25.3 SR5 removed them in 2023; Annex
      *> E.2 item 1 bullet 1), so each of the three activations below - CALL with the NESTED phrase, INVOKE of a
      *> factory method and a user-defined function - conforms and runs at 2002 and 2014. (A numeric formal would be rule
      *> 2 a)'s COMPUTE, which takes no figurative but ZERO at any edition.) The program does not print the formal: the
      *> pre-removal fill is the implementor's. The 2023 twins (pb3755-call-..., pb3755-invoke-..., pb3755-function-...)
      *> are refused COBOL0902 per lane.
      *>   cite.py --check 14.8.2.3.3 "the conformance rules are the same as for a MOVE statement" -> OK
      *>     14.8.2.3.3 2) d)
      *>   cite.py --check 14.9.25.3 "In all other cases, the move of an alphanumeric figurative constant (SPACE, QUOTE,
      *>     HIGH-VALUE, LOW-VALUE, ALL "literal", or ALL symbolic-character) to either a numeric item or a
      *>     numeric-edited item is prohibited" -> OK 14.9.25.3 5)
       IDENTIFICATION DIVISION.
       CLASS-ID. K3755P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K3755P.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 E PIC ZZ9.
       PROCEDURE DIVISION USING BY REFERENCE E.
           DISPLAY "INVOKE LANE ENTERED"
           GOBACK.
       END METHOD MN.
       END FACTORY.
       END CLASS K3755P.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. F3755P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 E PIC ZZ9.
       01 R PIC 9.
       PROCEDURE DIVISION USING E RETURNING R.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION F3755P.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3755P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K3755P
           FUNCTION F3755P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9.
       PROCEDURE DIVISION.
           CALL "N3755P" AS NESTED USING BY CONTENT HIGH-VALUE
           INVOKE K3755P "MN" USING BY CONTENT LOW-VALUE
           COMPUTE WS-R = FUNCTION F3755P(ALL "X")
           DISPLAY "FUNCTION LANE R=" WS-R
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3755P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 E PIC ZZ9.
       PROCEDURE DIVISION USING E.
           DISPLAY "CALL LANE ENTERED"
           GOBACK.
       END PROGRAM N3755P.
       END PROGRAM P3755P.
*>--- test
*> id: pb3755-content-all-multichar-numeric-edited-2002
*> rules: [GR-14.8.2.3.3-L2.2, SR-8.3.3.6.3-3]
*> portable: unverified
*>---
      *> kb/Work PB3755 - the activation arm asks the MOVE rules, the WHOLE of them, and §2023:8.3.3.6.3 SR3 is asked of every
      *> association a figurative constant takes (moved to it, compared with it, paired with it): "If the length of
      *> literal-1 is greater than one, it is not permitted to be associated with a numeric or numeric-edited item". So
      *> ALL "57" BY CONTENT into the PIC ZZ9 formal of a contained program activated with the NESTED phrase is the
      *> association MOVE ALL "57" TO <a numeric-edited item> is, and is COBOL0902 from 2002 (row
      *> all-literal-multichar-numeric-removed-2002, VCR row 7.13) - the edge the written MOVE has. Before this it
      *> compiled clean at every edition.
      *>   cite.py --check 8.3.3.6.3 "If the length of literal-1 is greater than one, it is not permitted to be
      *>     associated with a numeric or numeric-edited item" -> OK 8.3.3.6.3 3)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3755MC.
       PROCEDURE DIVISION.
           CALL "N3755MA" AS NESTED USING BY CONTENT ALL "57"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3755MA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 E PIC ZZ9.
       PROCEDURE DIVISION USING E.
           DISPLAY "ENTERED"
           GOBACK.
       END PROGRAM N3755MA.
       END PROGRAM N3755MC.
