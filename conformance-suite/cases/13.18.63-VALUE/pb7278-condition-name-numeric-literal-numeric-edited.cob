*>--- conformance-case
*> id: pb7278-condition-name-numeric-literal-numeric-edited
*> rules: [SR-13.18.63.3-6, SR-13.18.63.3-7]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7278. ISO 13.18.63.3 SR6: "If the item is of category numeric-edited, then, subject to Syntax
      *> rules 2 and 3, literals in formats 1, 2, and 4 of the VALUE clause may be numeric". Format 3, the
      *> condition-name VALUE, is not in the list, so a condition-name over a numeric-edited conditional variable
      *> takes the edited image SR7 describes, an alphanumeric or national literal. No earlier edition admits the
      *> numeric literal either: 2014 13.18.63.2 SR4 and 2002 13.16.61.2 SR4 give a class-alphanumeric item
      *> alphanumeric literals, and 1985 VI.5.15.4 GR1b gives a numeric edited item nonnumeric literals. So the one
      *> violation below is refused at every edition. The control is pb921_numeric_edited_value_formats, whose
      *> condition-names write the edited image.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7278CONDNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC ZZ9.99.
          88 A-TEN VALUE 10.
       PROCEDURE DIVISION.
       MAIN.
           SET A-TEN TO TRUE
           DISPLAY "A=[" WS-A "]"
           STOP RUN.
