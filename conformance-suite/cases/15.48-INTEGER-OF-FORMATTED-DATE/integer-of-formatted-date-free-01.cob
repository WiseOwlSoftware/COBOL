*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1-iofd-arity1
*> rules: [FMT-15.48.2]
*> portable: unverified
*>---
      *> ISO §2023:15.48.2 general format — FUNCTION INTEGER-OF-FORMATTED-DATE
      *> ( argument-1 argument-2 ). Neither argument is bracketed, so BOTH are
      *> required: the format admits exactly two, and one is not enough.
      *> The accepting side is 2014/l1_iofd_two_argument_format; the over-count
      *> is negative/l1-iofd-arity3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NEGIOFD1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE R =
               FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD")
           STOP RUN.
       END PROGRAM L1NEGIOFD1.
*>--- test
*> id: l1-iofd-arity3
*> rules: [FMT-15.48.2]
*> portable: unverified
*>---
      *> ISO §2023:15.48.2 general format — FUNCTION INTEGER-OF-FORMATTED-DATE
      *> ( argument-1 argument-2 ). Nothing follows argument-2 and nothing is
      *> bracketed, so there is no third position: unlike the FORMATTED-TIME /
      *> FORMATTED-DATETIME siblings, this format carries no optional offset
      *> argument to absorb one.
      *> The accepting side is 2014/l1_iofd_two_argument_format; the under-count
      *> is negative/l1-iofd-arity1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NEGIOFD3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D8 PIC X(8) VALUE "19950215".
       01 R  PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE R =
               FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" D8 0)
           STOP RUN.
       END PROGRAM L1NEGIOFD3.
*>--- test
*> id: l1-iofd-no-function-word
*> rules: [FMT-15.48.2]
*> portable: unverified
*>---
      *> ISO §2023:15.48.2 general format — FUNCTION INTEGER-OF-FORMATTED-DATE
      *> ( argument-1 argument-2 ): FUNCTION is UNDERLINED, so it is a required word
      *> of this format, exactly as INTEGER-OF-FORMATTED-DATE itself is.
      *>
      *> THE ARGUMENT-COUNT HALF OF THIS FORMAT IS CLOSED IN BOTH DIRECTIONS
      *> (2014/l1_iofd_two_argument_format accepts two; l1-iofd-arity1 and
      *> l1-iofd-arity3 reject one and three). The required-WORD half was tested
      *> only in the accepting direction, which is not a test of the requirement —
      *> the sibling row FMT-15.25.2 was overturned CONFORMS -> PARTIAL for that
      *> precise omission, and this row's own recorded evidence rests partly on the
      *> keyword-omitted routing.
      *>
      *> §2023:8.4.3.2.3 SR2 grants the only omission permission — "If intrinsic-
      *> function-name-1 or the ALL phrase is specified in the REPOSITORY paragraph
      *> … the word FUNCTION may be omitted from the function-identifier; otherwise
      *> the word FUNCTION is required" — and this unit has NO REPOSITORY paragraph,
      *> so the permission is withheld and the required word is missing. No data
      *> item of this name is declared either, so the parenthesised group is not a
      *> subscript on anything.
      *>
      *> ⚠ 2014 AND UP because that is where §2023:15.48 itself begins; below it the NAME
      *> is rejected first (COBOL1502, pinned elsewhere), which is a different
      *> rule about a different clause.
      *> The accepting side of the PERMISSION is
      *> 2014/l1_repository_bare_intrinsic_names, which writes this same reference
      *> bare under REPOSITORY. FUNCTION ALL INTRINSIC. and requires 0143951.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NEGIOFDNOFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D8 PIC X(8) VALUE "19950215".
       01 R  PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE R = INTEGER-OF-FORMATTED-DATE("YYYYMMDD" D8)
           STOP RUN.
       END PROGRAM L1NEGIOFDNOFN.
*>--- test
*> id: l1_iofd_two_argument_format
*> rules: [FMT-15.48.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:15.48.2 general format — FUNCTION INTEGER-OF-FORMATTED-DATE
      *> ( argument-1 argument-2 ): exactly two arguments, both required.
      *>
      *> THE FORMAT IS THE RULE. FUNCTION and INTEGER-OF-FORMATTED-DATE are both
      *> underlined, so both are required words; NEITHER argument is bracketed, so
      *> the admitted argument count is exactly two — no optional trailing
      *> argument, no repetition. The reject side covers BOTH halves the format
      *> asserts: negative/l1-iofd-arity1 and l1-iofd-arity3 for the argument count,
      *> and negative/l1-iofd-no-function-word for the underlined required word,
      *> whose one permission (§2023:8.4.3.2.3 SR2, the REPOSITORY paragraph) is
      *> exercised in the accepting direction by
      *> 2014/l1_repository_bare_intrinsic_names.
      *> §2023:8.3.5 SR2 makes the comma "a separator that may be used anywhere the
      *> separator space is used", so the format's one space admits a comma too.
      *>
      *> EXPECTED VALUES, from §2023:15.48.4 RV1 — "The returned value is the integer
      *> date form equivalent of the date represented by argument-2 when analyzed
      *> according to argument-1" — over §2023:15.5.2's integer date form ("a number of
      *> days succeeding December 31, 1600" on "a starting date of Monday,
      *> January 1, 1601"). 1995-02-15 is 143,950 days after 1601-01-01, hence
      *> integer date 143951; the leap years counted are the §2023:15.5.1 Note's
      *> (÷4, except a century, except a century ÷400).
      *> THE SAME DAY IS SPELLED THREE WAYS, so what is pinned is the analysis, not
      *> one string: the basic calendar format "YYYYMMDD" (§2023:15.3.1.2, eight
      *> characters), the extended calendar format "YYYY-MM-DD" (§2023:15.3.1.2, ten
      *> characters with the two hyphens present in the data), and the basic
      *> ordinal format "YYYYDDD" (§2023:15.3.1.4, seven characters) — 1995-02-15 is
      *> ordinal day 46 of 1995 (31 + 15). All three must return 143951.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IFD01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A8   PIC X(8)  VALUE "19950215".
       01 A10  PIC X(10) VALUE "1995-02-15".
       01 A7   PIC X(7)  VALUE "1995046".
       01 R7   PIC 9(7).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R7 =
               FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" A8)
           DISPLAY "BASIC=" R7
           COMPUTE R7 =
               FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD", A8)
           DISPLAY "BASIC-COMMA=" R7
           COMPUTE R7 =
               FUNCTION INTEGER-OF-FORMATTED-DATE("YYYY-MM-DD" A10)
           DISPLAY "EXTENDED=" R7
           COMPUTE R7 =
               FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYDDD" A7)
           DISPLAY "ORDINAL=" R7
           GOBACK.
       END PROGRAM L1IFD01.
