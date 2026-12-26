      *>--- conformance-case
      *> id: string_operands_display_usage
      *> rules: [SR-14.9.43.3-1, 2002-SR-14.8.39.2-1,
      *>    2014-SR-14.9.39.2-1, SR-14.9.43.3-5, 2014-SR-14.9.39.2-5,
      *>    2002-SR-14.8.39.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.39.2 SR1: "All literals shall be described as
      *> alphanumeric, boolean, or national literals, and all
      *> identifiers, except identifier-4, shall be described
      *> implicitly or explicitly as usage display or national." The
      *> legal side with usage display: an alphabetic, a numeric, a
      *> numeric-edited and a group item send, implicitly or explicitly
      *> of usage display, beside an alphanumeric literal;
      *> identifier-4, the pointer, is the one operand that may have
      *> another usage.
      *>
      *> The sending values follow one another: AB, 07, 9.5, XY, then
      *> the literal up to its slash. The pointer starts at 1 and ends
      *> one past the 11 characters.
      *>
      *> "All literals shall be described as alphanumeric, boolean, or
      *> national literals": a boolean literal sends its characters
      *> (GR3a), 101, and AB follows. Fails if a boolean literal is
      *> refused.
      *> §2023:14.9.43.3 SR5 (§2014:14.9.39.2 SR5, §2002:14.8.39.2 SR4)
      *> excludes an edited item as identifier-3 only: E sends its 9.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC AA VALUE "AB".
       01  N PIC 99 USAGE DISPLAY VALUE 7.
       01  E PIC 9.9.
       01  G.
           05  G1 PIC X VALUE "X".
           05  G2 PIC X VALUE "Y".
       01  D PIC X USAGE IS DISPLAY VALUE "/".
       01  R PIC X(14).
       01  RB PIC X(6) VALUE ALL "-".
       01  P PIC 99 USAGE COMP.
       01  P-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 9.5 TO E.
           MOVE ALL "*" TO R.
           MOVE 1 TO P.
           STRING A N E G DELIMITED BY SIZE
               "LM/NO" DELIMITED BY D
               INTO R WITH POINTER P.
           MOVE P TO P-E.
           DISPLAY R P-E.
           STRING B"101" "AB" DELIMITED BY SIZE INTO RB.
           DISPLAY RB.
           STOP RUN.
