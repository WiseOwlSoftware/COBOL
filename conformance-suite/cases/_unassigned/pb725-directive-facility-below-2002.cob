*>--- conformance-case
*> id: pb725-directive-facility-below-2002
*> rules: []
*> source-format: free
*> portable: unverified
*>---
      *> The ISO 7.3 compiler-directive FACILITY is a COBOL-2002 introduction - COBOL-85
      *> has no compiler directives at all, so a '>>' line cannot occur in a conforming
      *> COBOL-85 source and every directive word below is the introduction diagnostic
      *> COBOL0900, never a silent consume (kb/Work PB725: >>LISTING, >>PAGE, >>DEFINE,
      *> >>CALL-CONVENTION and the >>IF family all compiled CLEAN at --std 85 because the
      *> preprocessor held them in a flat name set with no edition column).
      *>
      *> The 85 edge is the 2002 text's: §2002:F.2 item 29 lists the facility as new
      *> ("Compiler directives instruct the compiler to take specific actions during
      *> compilation") and §2002:F.2 item 32 the conditional compilation directives.
      *>
      *> Directives sit at COLUMN 8 - column 7 is the fixed-form indicator area.
       >>LISTING ON
       >>PAGE PB725 THE 2002 DIRECTIVE FACILITY
       >>CALL-CONVENTION COBOL
       >>DEFINE PB725-N AS 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB725N02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
       >>IF PB725-N DEFINED
           MOVE 3 TO W-N
       >>END-IF
           DISPLAY "N=" W-N
           STOP RUN.
