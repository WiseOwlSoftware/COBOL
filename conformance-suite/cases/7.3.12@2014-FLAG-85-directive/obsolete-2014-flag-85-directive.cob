      *>--- conformance-case
      *> id: obsolete-2014-flag-85-directive
      *> rules: [2014-FMT-7.3.12.1]
      *> accept: [2014]
      *> flag: {kind: obsolete, at: [2014]}
      *> control: obsolete-2014-flag-85-directive-control
      *> source-format: fixed
      *>---
      *> §2014:7.3.12, the note: "The FLAG-85 directive is an obsolete
      *> element in this International Standard and is to be deleted from
      *> the next edition of standard COBOL."
      *> §2014:F.2 item 1 lists it. Its use is indicated by the mechanism
      *> of §2014:3.2.12 at the line marked <<, and the program runs. The
      *> control obsolete-2014-flag-85-directive-control has the
      *> directive FLAG-02 ALL OFF there, which is no obsolete element.
      *> Fails if the directive is refused, or if nothing at the marked
      *> line tells the use of an obsolete element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DF85.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE".
<<     >>FLAG-85 ALL OFF
           DISPLAY "AFTER".
           STOP RUN.
