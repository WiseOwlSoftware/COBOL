*>--- conformance-case
*> id: entry_convention_without_a_name
*> rules: [2002-FMT-11.8.5.1, 2014-FMT-11.9.6.1]
*> source-format: free
*> portable: unverified
*>---
*> §2002:11.8.5.1 gives the clause no form without entry-convention-name-1, and §2002:11.8.5.3 GR2: "The meaning of the
*> entry convention specified by entry-convention-name-1 is implementor-defined". No accepted use is portable, since the
*> text gives no name. The clause without a name fits no format, whatever names exist, so the program is illegal; a
*> compiler that accepts it fails. The later text has the same rule: §2014:11.9.6.1.
IDENTIFICATION DIVISION.
PROGRAM-ID. RENTRY.
OPTIONS.
    ENTRY-CONVENTION IS.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "X"
    STOP RUN.
