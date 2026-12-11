*>--- conformance-case
*> id: pb5922-concat-integer-function-unsigned-2002
*> rules: [SR-8.4.3.2.3-12]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB5922 - a diagnostic at --std 2002 cites the rule of 2002. §2002:8.4.2.2.2 SR10: "An integer function other than the
      *> integer form of the ABS function shall not be specified where an unsigned integer is required."
      *>   cite.py: OK  §2002:8.4.2.2.2 SR10
      *> FUNCTION CONCAT's numeric argument must be an unsigned integer and FUNCTION INTEGER is an integer function that is
      *> not ABS, so COBOL1627 names the rule of 2002 (CONCAT itself begins in COBOL-2023, which the edition gate also says).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922U02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(FUNCTION INTEGER(3) "A") TO W
           STOP RUN.
