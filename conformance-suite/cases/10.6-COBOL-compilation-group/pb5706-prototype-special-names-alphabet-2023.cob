*>--- conformance-case
*> id: pb5706-prototype-special-names-alphabet-2023
*> rules: [SR-10.6.2-4]
*> accept: {from: 2023}
*> source-format: free
*>---
      *> kb/Work PB5706. A program prototype's SPECIAL-NAMES paragraph may
      *> hold "only" the clauses §2002:10.5.2 SR5c and §2014:10.6.2 SR4c
      *> list: LOCALE, CURRENCY and DECIMAL-POINT. §2023:10.6.2 SR4c adds
      *> the ALPHABET and SYMBOLIC-CHARACTERS clauses. So the ALPHABET clause
      *> below is refused at 2002 and 2014 and legal at 2023, where the
      *> run unit's main displays OK (the prototype itself runs nothing).
      *> The paragraph holds the SYMBOLIC CHARACTERS clause too.
      *> §2023:10.6.2 SR4 b): "The environment division shall not contain an object-computer paragraph." The
      *> prototype has a SOURCE-COMPUTER paragraph, which no item forbids: a compiler that takes only the
      *> SPECIAL-NAMES and REPOSITORY paragraphs in a prototype refuses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRAL IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       SPECIAL-NAMES.
           ALPHABET AL IS NATIVE
           SYMBOLIC CHARACTERS SC IS 66.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X.
       PROCEDURE DIVISION USING P1.
       END PROGRAM PRAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRALM.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PRALM.
