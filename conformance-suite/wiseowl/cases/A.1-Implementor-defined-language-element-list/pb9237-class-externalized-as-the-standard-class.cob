      *>--- conformance-case
      *> id: pb9237-class-externalized-as-the-standard-class
      *> rules: [DOC-A.1-68]
      *> source-format: fixed
      *>---
      *> kb/Work PB9237. The formation rules of an externalized name
      *> are the implementor's (§2023:8.3.2.2; §2014:8.3.1.1.1;
      *> §2002:8.3.1.1.1; DOC-A.1-68): a name that begins with
      *> WiseOwl.Cobol.Runtime. in any case is the standard class
      *> BASE's (§2023:16.1) or one of its interfaces', so the AS
      *> literal of this CLASS-ID is refused.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB9237SC AS "WiseOwl.Cobol.Runtime.BASE".
       END CLASS PB9237SC.
