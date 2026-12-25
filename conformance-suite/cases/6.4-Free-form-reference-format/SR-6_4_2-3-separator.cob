*>--- conformance-case
*> id: SR-6_4_2-3-separator
*> rules: [SR-6.4.2-p3]
*> flag: {kind: syntax, at: {from: 2002}, unclosed: "the second
*>    pseudo-text, whose == is split, has no closing delimiter"}
*> control: SR-6_4_2-3-separator-control
*> source-format: free
*>---
*> §2023:6.4.2 p3 "All characters composing any multiple-character
*> separator or multiple-character indicator shall be specified on the
*> same line." The closing == is split over two lines.
       >>SOURCE FORMAT IS FREE
identification division.
program-id. SR6423S.
procedure division. replace ==qq== by ==display = *> <<
=.
qq "A".
stop run.
