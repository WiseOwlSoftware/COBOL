      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2ldt02-argument-class-length
      *> rules: [2002-AR-15.41.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.41.2 AR1 - "Argument-1 shall be of class alphanumeric or
      *>   national and shall be 8 character positions in length." Every
      *>   argument-1 below is of one of the two classes and 8 character
      *>   positions long, so each is ACCEPTED and formats the same date:
      *>   ALN-ITEM  PIC X(8) (class alphanumeric);
      *>   ALN-LIT   the alphanumeric literal "20260819";
      *>   ALN-GROUP an alphanumeric group of 8 positions (§2002:8.5.2: "an
      *>             alphanumeric group item has class and category
      *>             alphanumeric");
      *>   ALN-NE    PIC Z(7)9, numeric-edited of usage display, class
      *>             alphanumeric by §2002:8.5.2 Table 3 ("Numeric-edited (if
      *>             usage is display)");
      *>   NAT-ITEM  PIC N(8) (class national);
      *>   NAT-LIT   the national literal N"20260819";
      *>   NAT-NE    PIC Z(7)9 USAGE NATIONAL, numeric-edited of usage
      *>             national, class national by Table 3 ("Numeric-edited
      *>             (if usage is national)"); 8 character positions.
      *> Each returns the date in fr-FR's d_fmt (§2002:15.41.3 RV2;
      *>   DESIGN-locale-facility DETERMINATION L10, the culture's short
      *>   date pattern dd/MM/yyyy): "19/08/2026". A compiler that refused
      *>   any of these forms fails to compile the case; one that read the
      *>   argument as other than the 8 characters prints another date.
      *> The refusals beside it (not the closing witness): PIC 9(8) USAGE
      *>   NATIONAL, class numeric in 2002 (§2002:8.5.2.9 GR1; kb/Work
      *>   PB5625 reading B), g2ldt03-argument-numeric-national; and a
      *>   national item of 7 positions, g2ldt04-argument-national-seven.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LDT02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DX              PIC X(8) VALUE "20260819".
       01  DG.
           05  DG-Y        PIC X(4) VALUE "2026".
           05  DG-MD       PIC X(4) VALUE "0819".
       01  DZ              PIC Z(7)9.
       01  DN              PIC N(8) VALUE N"20260819".
       01  DNZ             PIC Z(7)9 USAGE NATIONAL.
       01  S               PIC X(12).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 20260819 TO DZ
           MOVE 20260819 TO DNZ
           MOVE FUNCTION LOCALE-DATE(DX FR) TO S
           DISPLAY "ALN-ITEM=[" S "]"
           MOVE FUNCTION LOCALE-DATE("20260819" FR) TO S
           DISPLAY "ALN-LIT=[" S "]"
           MOVE FUNCTION LOCALE-DATE(DG FR) TO S
           DISPLAY "ALN-GROUP=[" S "]"
           MOVE FUNCTION LOCALE-DATE(DZ FR) TO S
           DISPLAY "ALN-NE=[" S "]"
           MOVE FUNCTION LOCALE-DATE(DN FR) TO S
           DISPLAY "NAT-ITEM=[" S "]"
           MOVE FUNCTION LOCALE-DATE(N"20260819" FR) TO S
           DISPLAY "NAT-LIT=[" S "]"
           MOVE FUNCTION LOCALE-DATE(DNZ FR) TO S
           DISPLAY "NAT-NE=[" S "]"
           GOBACK.
       END PROGRAM G2LDT02.
      *>--- test
      *> id: g2ldt03-argument-numeric-national
      *> rules: [2002-AR-15.41.2-1]
      *> portable: unverified
      *>---
      *> §2002:15.41.2 AR1 - "Argument-1 shall be of class alphanumeric or
      *>   national and shall be 8 character positions in length." A is
      *>   class numeric (§2002:8.5.2.9 GR1, Table 3; kb/Work PB5625
      *>   reading B), not alphanumeric or national, though 8 character
      *>   positions,
      *>   so the reference at line 27 is refused. This refusal stands
      *>   beside the accepted case g2ldt02-argument-class-length; it is
      *>   not the closing witness.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LDT03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC 9(8) USAGE NATIONAL VALUE 20260819.
       01  S               PIC X(12).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE(A FR) TO S
           DISPLAY S
           STOP RUN.
      *>--- test
      *> id: g2ldt04-argument-national-seven
      *> rules: [2002-AR-15.41.2-1]
      *> portable: unverified
      *>---
      *> §2002:15.41.2 AR1 - "Argument-1 shall be of class alphanumeric or
      *>   national and shall be 8 character positions in length." A is
      *>   class national but 7 character positions, not 8,
      *>   so the reference at line 25 is refused. This refusal stands
      *>   beside the accepted case g2ldt02-argument-class-length; it is
      *>   not the closing witness.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LDT04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC N(7) VALUE N"2026081".
       01  S               PIC X(12).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE(A FR) TO S
           DISPLAY S
           STOP RUN.
      *>--- test
      *> id: pb5615-locale-date-alphabetic-argument-2002
      *> rules: [2002-AR-15.41.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5615 - §2002:15.41.2 AR1: "Argument-1 shall be of class
      *>   alphanumeric or national and shall be 8 character positions
      *>   in length." and §2002:8.5.2.1: "An alphabetic data item may be
      *>   specified wherever an elementary alphanumeric data item is
      *>   permitted as an operand." D is PIC A(8): at COBOL-2002 it is
      *>   argument-1 of LOCALE-DATE, holding the date 2026-08-19, which
      *>   fr-FR formats dd/MM/yyyy as "19/08/2026" (DESIGN-locale-facility
      *>   DETERMINATION L10, as 15.41@2002-LOCALE-DATE-FUNCTION's
      *>   g2002-locale-date-function). It fails if the PIC A argument is
      *>   refused (COBOL1627). From COBOL-2014 the sentence is withdrawn
      *>   (§2014:E.2) and the argument is refused (the diagnostics file
      *>   pb5615-locale-date-alphabetic-argument-refused).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5615LD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D               PIC A(8) VALUE "20260819".
       01  S               PIC X(12).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE(D FR) TO S
           DISPLAY "DATE-FR=[" S "]"
           GOBACK.
       END PROGRAM PB5615LD.
      *>--- test
      *> id: g2002-locale-date-function
      *> rules: [2002-AR-15.41.2-3, 2002-RV-15.41.3-1, 2002-RV-15.41.3-2, 2002-RV-15.41.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.41.2 AR3 - locale-name-1 is associated with a locale in
      *>   SPECIAL-NAMES (FR, GER, USA, XX); each use below is ACCEPTED
      *>   and runs. A compiler that refused a declared name fails to
      *>   compile this case.
      *> §2002:15.41.3 RV1 - a named locale formats the date (DATE-FR,
      *>   DATE-DE, NAMED-OVER-CUR: the name wins over the current LC_TIME);
      *>   omitted, the current locale is used: CUR-FR after SET LOCALE
      *>   LC_TIME TO FR, CUR-KEEP after switching only LC_COLLATE
      *>   (§2002:14.5.6, items 3 and 8: only LC_TIME of the current locale is
      *>   used, and an unswitched category keeps its locale), CUR-DE after
      *>   SET LOCALE LC_TIME TO GER. XX names an unavailable locale: the
      *>   EC-LOCALE-MISSING declarative runs (HANDLED-LOCALE-MISSING).
      *> §2002:15.41.3 RV2 - the date 2026-08-19 in each locale's d_fmt
      *>   (DESIGN-locale-facility DETERMINATION L10: the culture's short
      *>   date pattern): fr-FR dd/MM/yyyy "19/08/2026", de-DE dd.MM.yyyy
      *>   "19.08.2026", en-US M/d/yyyy "8/19/2026"; a national argument-1
      *>   formats the same date (DATE-NAT-FR).
      *> §2002:15.41.3 RV3 - the length follows the locale's format: 10
      *>   under fr-FR, 9 under en-US (LEN-FR, LEN-US).
      *> No line depends on the host's user default locale: the current
      *> locale is always set by SET LOCALE before an omitted locale-name.
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LDT01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR"
           LOCALE GER IS "de-DE"
           LOCALE USA IS "en-US"
           LOCALE XX IS "xx-NOWHERE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D               PIC X(8) VALUE "20260819".
       01  DN              PIC N(8) VALUE N"20260819".
       01  S               PIC X(12).
       01  N               PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           IF FUNCTION EXCEPTION-STATUS = "EC-LOCALE-MISSING"
               DISPLAY "HANDLED-LOCALE-MISSING"
           ELSE
               DISPLAY "HANDLED-OTHER"
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE(D FR) TO S
           DISPLAY "DATE-FR=[" S "]"
           MOVE FUNCTION LOCALE-DATE(D GER) TO S
           DISPLAY "DATE-DE=[" S "]"
           MOVE FUNCTION LOCALE-DATE(D USA) TO S
           DISPLAY "DATE-US=[" S "]"
           MOVE FUNCTION LOCALE-DATE(DN FR) TO S
           DISPLAY "DATE-NAT-FR=[" S "]"
           MOVE FUNCTION LENGTH(FUNCTION LOCALE-DATE(D FR)) TO N
           DISPLAY "LEN-FR=" N
           MOVE FUNCTION LENGTH(FUNCTION LOCALE-DATE(D USA)) TO N
           DISPLAY "LEN-US=" N
           SET LOCALE LC_TIME TO FR
           MOVE FUNCTION LOCALE-DATE(D) TO S
           DISPLAY "CUR-FR=[" S "]"
           SET LOCALE LC_COLLATE TO GER
           MOVE FUNCTION LOCALE-DATE(D) TO S
           DISPLAY "CUR-KEEP=[" S "]"
           MOVE FUNCTION LOCALE-DATE(D GER) TO S
           DISPLAY "NAMED-OVER-CUR=[" S "]"
           SET LOCALE LC_TIME TO GER
           MOVE FUNCTION LOCALE-DATE(D) TO S
           DISPLAY "CUR-DE=[" S "]"
           MOVE FUNCTION LOCALE-DATE(D XX) TO S
           DISPLAY "AFTER-MISSING"
           GOBACK.
       END PROGRAM G2LDT01.
