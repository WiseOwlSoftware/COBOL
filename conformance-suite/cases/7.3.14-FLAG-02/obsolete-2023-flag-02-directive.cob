      *>--- conformance-case
      *> id: obsolete-2023-flag-02-directive
      *> rules: [FMT-7.3.14.2]
      *> accept: {from: 2023}
      *> flag: {kind: obsolete, at: {from: 2023}}
      *> control: obsolete-2023-flag-02-directive-control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.1, the note: "The FLAG-02 directive is an obsolete
      *> element in this Working Draft International Standard and is to
      *> be deleted from the next edition of standard COBOL".
      *> §2023:F.2 item 1 lists it. Its use is indicated by the mechanism
      *> of §2023:4.2.13 at the line marked <<, and the program runs. The
      *> control obsolete-2023-flag-02-directive-control has the
      *> directive FLAG-14 ALL OFF there, which is no obsolete element.
      *> Fails if the directive is refused, or if nothing at the marked
      *> line tells the use of an obsolete element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DF02.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE".
<<     >>FLAG-02 ALL OFF
           DISPLAY "AFTER".
           STOP RUN.
