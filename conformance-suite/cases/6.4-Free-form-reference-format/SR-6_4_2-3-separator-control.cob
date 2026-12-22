      *>--- conformance-case
      *> id: SR-6_4_2-3-separator-control
      *> rules: [SR-6.4.2-p3]
      *> accept: {from: 2002}
      *> source-format: free
      *>---
      *> §2023:6.4.2 p3. Control of SR-6_4_2-3-separator: the == that closes
      *> the second pseudo-text stands on one line; displays A.
       >>SOURCE FORMAT IS FREE
identification division.
program-id. SR6423SC.
procedure division. replace ==qq== by ==display
==.
qq "A".
stop run.
