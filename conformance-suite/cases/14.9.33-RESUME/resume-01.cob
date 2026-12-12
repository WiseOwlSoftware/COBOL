      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1154-resume-at-in-f3-when
      *> rules: [SR-14.9.33.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.33.3 SR1 — a RESUME in a WHEN phrase of an exception-checking
      *> PERFORM shall specify the NEXT STATEMENT phrase; RESUME AT procedure-name is
      *> the declarative form.
      *>   cite.py: OK  §2023:14.9.33.3 SR1  (Syntax rules)
      *> The statement is the only violation; the program is otherwise legal.
      *> Expected: COBOL1610, positioned at the offending statement (kb/Work PB1154).
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-SIZE
               RESUME AT DONE
           END-PERFORM.
       DONE.
           STOP RUN.
      *>--- test
      *> id: l1c24-resume-at-declarative-paragraph
      *> rules: [SR-14.9.33.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.33.3 SR3 — RESUME AT a DECLARATIVE paragraph
      *> "Procedure-name-1 shall be a procedure-name in the
      *> nondeclarative portion of the function, method, or program."
      *>   cite.py --check 14.9.33.3 "Procedure-name-1 shall be a
      *>   procedure-name in the nondeclarative portion of the
      *>   function, method, or program."
      *>     -> OK §2023:14.9.33.3 SR3 (Syntax rules)
      *> The RESUME is inside a (non-GLOBAL) declarative (SR1, SR2
      *> satisfied); its target HZ-Q is a paragraph of that same
      *> declarative section, i.e. in the DECLARATIVE portion. The only
      *> violation is SR3. RESUME first appears in ISO/IEC 1989:2002.
       >>TURN EC-USER-RZ CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24D.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HZ SECTION. USE AFTER EXCEPTION CONDITION EC-USER-RZ.
       HZ-P.
           RESUME AT HZ-Q.
       HZ-Q.
           DISPLAY "HZ-Q".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           RAISE EXCEPTION EC-USER-RZ.
           STOP RUN.
      *>--- test
      *> id: l1c24-resume-at-declarative-section
      *> rules: [SR-14.9.33.3-3]
      *> portable: unverified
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
           RESUME AT HZ.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           RAISE EXCEPTION EC-USER-RZ.
           STOP RUN.
