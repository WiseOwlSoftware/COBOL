*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1-iofd-arg1-data-item
*> rules: [AR-15.48.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.48.3 AR1 — "Argument-1 shall be a national or alphanumeric
      *> LITERAL." The LITERAL half: a PIC X(8) data item holding the very same
      *> eight characters is of an admitted class and is still not a literal, so
      *> the class screen alone cannot reject it. Its content is only known at run
      *> time, which is why the rule closes the shape and not merely the class.
      *> The accepting side is 2014/l1_iofd_national_literal_arg1 (both admitted
      *> classes, written as literals).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NEGIOFDITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FMT PIC X(8) VALUE "YYYYMMDD".
       01 D8  PIC X(8) VALUE "19950215".
       01 R   PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE R =
               FUNCTION INTEGER-OF-FORMATTED-DATE(FMT D8)
           STOP RUN.
       END PROGRAM L1NEGIOFDITEM.
*>--- test
*> id: l1-iofd-arg1-numeric-literal
*> rules: [AR-15.48.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.48.3 AR1 — "Argument-1 shall be a national or alphanumeric literal."
      *> A numeric literal is of neither admitted class, so this program is not
      *> legal COBOL and must be rejected. That much is the rule, and it is what
      *> this case witnesses.
      *>
      *> ⚠ WHAT IT DOES *NOT* WITNESS — stated here because an earlier draft of this
      *> header claimed the opposite twice, and a negative that misdescribes its own
      *> mechanism is how a screen gets deleted with the test still green.
      *>  · It is NOT true that "the literal-shape screen passes it". The shape
      *>    screen asks whether argument-1 bound as a string literal; a numeric
      *>    literal did not, so COBOL1517 fires on this program as well.
      *>  · It is NOT true that "only both together reject it". THREE overlapping
      *>    screens reject this one program: the position-0 class rule of r1, the
      *>    CROSS-argument rule of r3 ("Argument-2 shall be a data item of the same
      *>    type as argument-1" — a numeric argument-1 can agree with no admitted
      *>    argument-2 class at all), and the literal-shape screen. Two of the three
      *>    report the same diagnostic, which is the one recorded in the .err.
      *>  · Consequently this case CANNOT isolate r1's class half from r3's cross
      *>    rule: delete the position-0 class screen and the program is still
      *>    rejected. Nor can any source shape isolate them here — an argument-2 of
      *>    the same class as a NUMERIC argument-1 is itself numeric, and fails its
      *>    own class rule. Evidence that the position-0 screen specifically is
      *>    alive has to come from asserting its message text in a unit test, not
      *>    from a corpus rejection.
      *>
      *> The SHAPE half of r1 — an admitted class that is not a literal — is
      *> isolated cleanly by negative/l1-iofd-arg1-data-item (its class screen is
      *> clean and only the shape screen fires). The accepting side, both admitted
      *> classes written as literals, is 2014/l1_iofd_national_literal_arg1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NEGIOFDNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D8 PIC X(8) VALUE "19950215".
       01 R  PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE R =
               FUNCTION INTEGER-OF-FORMATTED-DATE(19950215 D8)
           STOP RUN.
       END PROGRAM L1NEGIOFDNUM.
*>--- test
*> id: l1_iofd_national_literal_arg1
*> rules: [AR-15.48.3-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:15.48.3 AR1 — "Argument-1 shall be a national or alphanumeric
      *> literal": the NATIONAL alternative, which nothing in the corpus exercised.
      *>
      *> ⛔ THE RULE NAMES TWO CLASSES AND ONE SHAPE, and only the alphanumeric
      *> class was ever written. Every existing INTEGER-OF-FORMATTED-DATE golden
      *> passes an alphanumeric literal, and the two negative fixtures around this
      *> function both constrain ARGUMENT-2 (r3), so the national arm of r1 has
      *> never been contradicted — a rule half-exercised reads as enforced. Both
      *> alternatives are written here, side by side, and must return the SAME
      *> integer: the class of the format literal changes how the argument is
      *> spelled, never what date it denotes.
      *>
      *> §2023:15.48.3 AR3 — "Argument-2 shall be a data item of the same type as
      *> argument-1" — forces the pairing: an alphanumeric format takes a PIC X
      *> item, a national format a PIC N item. (The mismatched pairing is already
      *> pinned the other way by negative/pb58-iofd-national.)
      *>
      *> THE VALUE, from §2023:15.48.4 RV1 ("the integer date form equivalent of the date
      *> represented by argument-2 when analyzed according to argument-1") over
      *> §2023:15.5.2 ("a number of days succeeding December 31, 1600", starting date
      *> Monday, January 1, 1601): 1995-02-15 is 143,950 days after 1601-01-01, so
      *> its integer date form is 143951. "YYYYMMDD" is the §2023:15.3.1.2 basic
      *> calendar date format in both classes — the format's eight characters are
      *> 'Y','M','D' letters, which the national character repertoire contains.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IFD02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A8   PIC X(8) VALUE "19950215".
       01 ND8  PIC N(8) VALUE N"19950215".
       01 R7   PIC 9(7).
       PROCEDURE DIVISION.
       MAIN.
      *> r1's ALPHANUMERIC alternative, with r3's alphanumeric argument-2.
           COMPUTE R7 =
               FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" A8)
           DISPLAY "ANUM-LITERAL=" R7
      *> r1's NATIONAL alternative, with r3's national argument-2.
           COMPUTE R7 =
               FUNCTION INTEGER-OF-FORMATTED-DATE(N"YYYYMMDD" ND8)
           DISPLAY "NAT-LITERAL=" R7
           GOBACK.
       END PROGRAM L1IFD02.
*>--- test
*> id: pb4507-iofd-figurative-argument-2
*> rules: [AR-15.48.3-3]
*> portable: unverified
*>---
      *> PB4507 - ISO §2023:15.48.3 AR3: argument-2 "shall be a data item of the same type as argument-1". A figurative constant
      *> is of class alphanumeric, so the class screen admits it; it is not a data item, so the data-item rule alone refuses it
      *> (the sibling of pb58-iofd-literal). Moving the data-item question to the function-identifier-aware predicate must
      *> keep this refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGIOFDFIGURATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R     PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" SPACE).
           STOP RUN.
*>--- test
*> id: pb4507_iofd_function_identifier_argument_2
*> rules: [AR-15.48.3-3]
*> accept: [2014]
*> portable: unverified
*>---
      *> PB4507 - ISO §2023:15.48.3 AR3: "Argument-2 shall be a data item of the same type as argument-1." (cite.py --check
      *> 15.48.3 OK) and §2023:8.4.3.2.4 GR1: "A function-identifier references a temporary data item whose value is
      *> determined when the function is referenced at runtime." (cite.py --check 8.4.3.2.4 OK). A function-identifier
      *> whose type is alphanumeric IS a data item of argument-1's alphanumeric type, so argument-2 may be one; the rule
      *> excludes a LITERAL (negative/pb58-iofd-literal), a figurative constant (negative/pb4507-iofd-figurative-argument-2)
      *> and an expression. The binder used to admit only a field operand and refused the function with COBOL1627.
      *>
      *> EXPECTED VALUES, from §2023:15.48.4 RV1 over §2023:15.5.2's integer date form (days succeeding December 31, 1600):
      *> 2000-03-01 is 145792 (1601-01-01 is 1; the 399 years 1601 to 1999 hold 399 * 365 = 145635 days plus 96 leap
      *> days (99 multiples of 4 from 1604 to 1996, less 1700, 1800 and 1900), so 2000-01-01 is 145635 + 96 + 1 = 145732;
      *> 2000-03-01 adds January's 31 and February's 29 days). 1995-02-15 is 143951 (the
      *> sibling golden l1_iofd_two_argument_format). FUNCTION UPPER-CASE and FUNCTION TRIM leave the digits and hyphens
      *> as written, so every spelling below must return the date of the plain data item. Each leg fails if the
      *> function-identifier is refused (the compile stops) or is read as anything but its returned value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4507IOFD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D   PIC X(10) VALUE "2000-03-01".
       01 WS-P   PIC X(12) VALUE "  1995-02-15".
       01 R7     PIC 9(7).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R7 =
               FUNCTION INTEGER-OF-FORMATTED-DATE("YYYY-MM-DD" WS-D)
           DISPLAY "ITEM=" R7
           COMPUTE R7 = FUNCTION INTEGER-OF-FORMATTED-DATE
               ("YYYY-MM-DD", FUNCTION UPPER-CASE(WS-D))
           DISPLAY "UPPER=" R7
           COMPUTE R7 = FUNCTION INTEGER-OF-FORMATTED-DATE
               ("YYYY-MM-DD" FUNCTION TRIM(WS-P))
           DISPLAY "TRIM=" R7
           COMPUTE R7 = FUNCTION INTEGER-OF-FORMATTED-DATE
               ("YYYY-MM-DD" WS-D(1:10))
           DISPLAY "REFMOD=" R7
           GOBACK.
       END PROGRAM PB4507IOFD.
