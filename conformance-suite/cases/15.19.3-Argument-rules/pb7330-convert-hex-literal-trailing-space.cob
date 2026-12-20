*>--- conformance-case
*> id: pb7330-convert-hex-literal-trailing-space
*> rules: [AR-15.19.3-4]
*> source-format: free
*> portable: unverified
*>---
      *> PB7330 - ISO §2023:15.19.3 AR4: "When the source-format is HEX, argument-1 shall be a valid string of hexadecimal digits
      *> of display or national usage representing complete bytes." The hexadecimal digits are "the basic digits '0' through
      *> '9' and the basic letters 'A' through 'F'" (§2023:8.3.3.1), so the two spaces after 41 are characters of argument-1
      *> that are no digits. A compiler that trims them as padding accepts it and fails. Refused with COBOL1514 (§2023:4.2.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONVHEXSPACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONVERT("41  " HEX ANUM) TO R.
           STOP RUN.
