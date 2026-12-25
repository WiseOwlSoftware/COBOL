*>--- conformance-case
*> id: pb7331-find-string-decimal-point-literal
*> rules: [AR-15.37.3-3]
*> source-format: free
*> portable: unverified
*>---
      *> PB7331 - ISO §2023:15.37.3 AR3: "argument-3 shall be an integer data item or integer literal."
      *> §2023:8.3.3.3.2: "An integer literal is a fixed-point numeric literal that contains no decimal point", so 1.0 is not one although its value
      *> is integral. A compiler that tests only the value (§2023:15.3's integer argument type) accepts it and fails. Refused
      *> with COBOL1627.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGFINDSTRDECPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION FIND-STRING("abcabc" "bc" 1.0) TO N.
           STOP RUN.
