      *>--- conformance-case
      *> id: l1c24-resume-at-declarative-section
      *> rules: [SR-14.9.33.3-3, 2014-SR-14.9.31.2-3,
      *>    2002-SR-14.8.31.2-3]
      *> requires: [A.4.12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: l1c24-resume-at-declarative-paragraph-control
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.33.3 SR3 — RESUME AT a DECLARATIVE section name
      *> "Procedure-name-1 shall be a procedure-name in the
      *> nondeclarative portion of the function, method, or program."
      *>   cite.py --check 14.9.33.3 "Procedure-name-1 shall be a
      *>   procedure-name in the nondeclarative portion of the
      *>   function, method, or program."
      *>     -> OK §2023:14.9.33.3 SR3 (Syntax rules)
      *> The RESUME is inside a (non-GLOBAL) declarative (SR1, SR2
      *> satisfied); its target HZ is the declarative SECTION itself,
      *> a procedure-name in the DECLARATIVE portion. The only
      *> violation is SR3 (section-name arm; the paragraph arm is
      *> l1c24-resume-at-declarative-paragraph).
       >>TURN EC-USER-RZ CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24E.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HZ SECTION. USE AFTER EXCEPTION CONDITION EC-USER-RZ.
       HZ-P.
<<         RESUME AT HZ.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           RAISE EXCEPTION EC-USER-RZ.
           STOP RUN.
