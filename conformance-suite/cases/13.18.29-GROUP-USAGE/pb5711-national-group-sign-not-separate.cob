*>--- conformance-case
*> id: pb5711-national-group-sign-not-separate
*> rules: [SR-13.18.29.3-3, 2014-SR-13.18.29.2-3]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 13.18.29.3 SR3: under GROUP-USAGE NATIONAL "Any signed numeric data items shall be described with
      *> the SIGN IS SEPARATE clause". N is described with SIGN IS LEADING, which is not SEPARATE, inside the
      *> subordinate group H, itself implicitly GROUP-USAGE NATIONAL (SR3's last sentence); the group G's own
      *> SIGN clause is overridden by N's (13.18.52.4 GR3). The program shall be refused (COBOL1653). kb/Work PB5711:
      *> it compiled clean at 2002 and 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5711NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL SIGN IS TRAILING SEPARATE.
           05 H.
              10 N PIC S9(3) SIGN IS LEADING.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED"
           STOP RUN.
