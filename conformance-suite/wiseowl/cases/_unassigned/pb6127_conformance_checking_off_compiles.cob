*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6127_conformance_checking_off_compiles
*> rules: []
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB6127 - ISO 2023 4.2.2: "This warning mechanism shall provide a suboption for
      *> selection or suppression of checking for violations of the set of conformance rules
      *> specified in 14.8.2, Parameters and 14.8.3, Returning items, and in 9.3.8.2.3,
      *> Conformance between interfaces." (cite.py --check 4.2.2 -> OK). The suboption is the
      *> compile option --conformance-checking on|off (on by default).
      *> WS-A is PIC 9(4) and the formal L-X is PIC X(4): BY REFERENCE the two shall have the same
      *> PICTURE (14.8.2.3.2 rule 2), a violation, so with the checking on the CALL is refused
      *> (COBOL1688) and with it off no such check is made and the CALL is bound. The four
      *> storage positions of WS-A hold the characters 0007 as a PIC 9(4) DISPLAY item, which
      *> the formal reads as the characters of its own PIC X(4) item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6127OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
           CALL "PB6127OFFI" AS NESTED USING BY REFERENCE WS-A
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6127OFFI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE L-X.
           DISPLAY L-X
           GOBACK.
       END PROGRAM PB6127OFFI.
       END PROGRAM PB6127OFF.
