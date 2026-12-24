*>--- conformance-case
*> id: l1_fdt_argument1_literal_kinds
*> rules: [AR-15.40.3-1, RV-15.6-T21.34, 2014-RV-15.6-T22.30,
*>    2014-AR-15.36.2-1]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> ISO §2023:15.40.3 AR1 - "Argument-1 shall be a national or alphanumeric
      *> literal." BOTH admitted spellings, and the OBSERVABLE that tells
      *> them apart: §2023:15.40.1's type table makes the FUNCTION's type follow
      *> argument-1's ("Alphanumeric | Alphanumeric", "National | National"),
      *> so an alphanumeric format literal yields a result a PIC X item may
      *> receive and a national one yields a national result.
      *>
      *> ⚠ ONLY ONE OF THE TWO MOVES BELOW DISCRIMINATES, and §2023:14.9.25.3
      *> rule 10's Table 16 says which. Its Alphanumeric row gives National
      *> "Yes", so the NAT- lines would compile even if the result were
      *> mis-typed alphanumeric; its National row gives Alphanumeric "No", so
      *> the AN- lines are the ones a mis-typing breaks. The missing half -
      *> that the NATIONAL literal really does make the function national -
      *> is the negative l1-fdt-national-result-to-alphanumeric, which is
      *> what makes r1's national leg OBSERVABLE rather than merely
      *> accepted. This file's own job is the accept side of both spellings:
      *> both are admitted and both compute the same value.
      *>
      *> The other half of r1 - LITERAL-ness - is the negative corpus:
      *> l1-fdt-argument1-not-a-literal (COBOL1517, a PIC X data item) and
      *> l1-fdt-argument1-boolean-literal (COBOL1627, a literal that is
      *> neither national nor alphanumeric).
      *>
      *> Derivation of the values (§2023:15.5.2 integer date 1 = 1601-01-01, so
      *> 143951 = 1995-02-15; §2023:15.5.5 45296 seconds past midnight = 12:34:56;
      *> §2023:15.3.3.7 combined = date, T, time, basic with basic and extended
      *> with extended; §2023:15.3.3.1 an extended common time format carries its
      *> two colons in the data, §2023:15.3.1.2 an extended calendar date its two
      *> hyphens).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDT02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC X(40).
       01 NR PIC N(40).
       01 D  PIC 9(7) VALUE 143951.
       01 S  PIC 9(5) VALUE 45296.
       01  NR-E PIC X(40).
       PROCEDURE DIVISION.
       MAIN.
      *> The ALPHANUMERIC-literal row of §2023:15.40.1's table.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" D S) TO R
           DISPLAY "AN-BASIC=" R
      *> The NATIONAL-literal row of the same table.
           MOVE FUNCTION FORMATTED-DATETIME(N"YYYYMMDDThhmmss" D S)
               TO NR
           IF NR = N"19950215T123456"
               MOVE "19950215T123456" TO NR-E
           ELSE
               MOVE ALL "?" TO NR-E
           END-IF
           DISPLAY "NAT-BASIC=" NR-E
      *> Both rows again over an EXTENDED combined format, so the spelling of
      *> the literal cannot be confused with the shape of the format.
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ss" D S)
               TO R
           DISPLAY "AN-EXT=" R
           MOVE FUNCTION FORMATTED-DATETIME(N"YYYY-MM-DDThh:mm:ss" D S)
               TO NR
           IF NR = N"1995-02-15T12:34:56"
               MOVE "1995-02-15T12:34:56" TO NR-E
           ELSE
               MOVE ALL "?" TO NR-E
           END-IF
           DISPLAY "NAT-EXT=" NR-E
           STOP RUN.
