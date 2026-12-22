*>--- conformance-case
*> id: 2002-DOC-B_1-174
*> rules: [2002-DOC-B.1-174, 2014-DOC-A.1-192]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> §2002:13.16.58.3 GR12: size and permitted range are the
      *> implementor's. DOC-A.1-207: FLOAT-SHORT binary32 (4 bytes, up
      *> to about 3.4028235E+38), FLOAT-LONG / FLOAT-EXTENDED binary64
      *> (8 bytes, up to about 1.7976931348623157E+308).  A value inside
      *> the range is stored; one outside raises the size error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2B1174.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FS USAGE FLOAT-SHORT.
       01 FL USAGE FLOAT-LONG.
       01 FE USAGE FLOAT-EXTENDED.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "LEN " FUNCTION BYTE-LENGTH(FS) " "
               FUNCTION BYTE-LENGTH(FL) " " FUNCTION BYTE-LENGTH(FE)
           COMPUTE FS = 3.4E+38
               ON SIZE ERROR DISPLAY "FS IN-BIG SE"
               NOT ON SIZE ERROR DISPLAY "FS IN-BIG OK"
           END-COMPUTE
           COMPUTE FS = 3.5E+38
               ON SIZE ERROR DISPLAY "FS OVER SE"
               NOT ON SIZE ERROR DISPLAY "FS OVER OK"
           END-COMPUTE
           COMPUTE FL = 1.7E+308
               ON SIZE ERROR DISPLAY "FL IN-BIG SE"
               NOT ON SIZE ERROR DISPLAY "FL IN-BIG OK"
           END-COMPUTE
           COMPUTE FL = 1.7E+308 * 10
               ON SIZE ERROR DISPLAY "FL OVER SE"
               NOT ON SIZE ERROR DISPLAY "FL OVER OK"
           END-COMPUTE
           COMPUTE FE = 1.7E+308
               ON SIZE ERROR DISPLAY "FE IN-BIG SE"
               NOT ON SIZE ERROR DISPLAY "FE IN-BIG OK"
           END-COMPUTE
           COMPUTE FE = 1.7E+308 * 10
               ON SIZE ERROR DISPLAY "FE OVER SE"
               NOT ON SIZE ERROR DISPLAY "FE OVER OK"
           END-COMPUTE
           STOP RUN.
