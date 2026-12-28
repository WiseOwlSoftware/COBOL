- **D-N8 — a group sender into a national DYNAMIC LENGTH receiver**.
  §2023:14.9.25.4 GR4 makes the move a byte copy and §2023:8.5.1.10.4 sets the receiver's new length to the content's. An odd
  byte count cannot be national content (§7, A.1 item 213: two bytes per position), and the standard has no rule for it: the space fill
  of a move belongs to a receiver of a fixed size, and this receiver takes the size of the content. Wise Owl COBOL completes
  the last position with an alphanumeric space, which is also the content a fixed national receiver
  gets from the fill: `MOVE G3 TO DN` with
  a three-byte `G3` leaves `DN` two positions long and `FUNCTION LENGTH(DN)` = 4 (§2023:15.50.4 RV6 counts bytes). GnuCOBOL
  3.2 has no dynamic-length items. The READ of an elementary dynamic-length national record completes an odd
  byte count in the same way. <!-- maintainers: Implementing site: `ReceivingStore.ContentCharacters` over `NationalImage.FromStorage`. Witness:
  `conformance:cases/13.18.60-USAGE/pb546_group_into_national_dynamic`. -->
