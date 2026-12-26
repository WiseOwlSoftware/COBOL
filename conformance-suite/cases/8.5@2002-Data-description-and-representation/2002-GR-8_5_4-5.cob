      *>--- conformance-case
      *> id: 2002-GR-8_5_4-5
      *> rules: [2002-GR-8.5.4-5, 2014-GR-8.5.4-p1, 2014-GR-8.5.4-6,
      *>    GR-8.5.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.5.4 GR5, §2014:8.5.4 GR6 and §2023:8.5.4 GR6 name, as
      *> a zero-length item, "An intrinsic function that returns a zero-length
      *> value." (The item exists when its length at execution time is
      *> zero.) ZL-GRP is a national group with no occurrence of its
      *> table. DISPLAY-OF returns an alphanumeric character for each
      *> national one of its argument, and the length of its value
      *> "depends on the number of characters contained in argument-1"
      *> (§2002:15.21.3 RV4, §2014:15.23.3 RV4, §2023:15.26.4 RV4), so
      *> here it is zero.
      *> The argument rules of DISPLAY-OF ask for class national and
      *> for no least length. LENGTH of the value is 0, and
      *> STRING puts nothing between the A and the B.
      *> Fails if the function returns a space or another character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CNT     PIC 9 VALUE 0.
       01 ZL-GRP     GROUP-USAGE NATIONAL.
          05 ZL-CH   PIC N OCCURS 0 TO 5 TIMES DEPENDING ON WS-CNT.
       01 WS-OUT     PIC X(7) VALUE ALL "*".
       PROCEDURE DIVISION.
           IF FUNCTION LENGTH(FUNCTION DISPLAY-OF(ZL-GRP)) = 0
               DISPLAY "LEN 0"
           ELSE
               DISPLAY "LEN NOT 0"
           END-IF
           MOVE SPACES TO WS-OUT
           STRING "A" FUNCTION DISPLAY-OF(ZL-GRP) "B"
               DELIMITED BY SIZE INTO WS-OUT
           END-STRING
           DISPLAY "[" WS-OUT "]"
           STOP RUN.
