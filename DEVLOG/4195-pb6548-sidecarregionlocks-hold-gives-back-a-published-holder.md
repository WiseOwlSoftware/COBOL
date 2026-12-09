## Entry 4195 — 2026-11-30 13:35 PST — PB6548: SidecarRegionLocks.Hold gives back a published holder when its look throws

`SidecarRegionLocks.Hold` published a holder file and then called `Look` outside any guard. A listing that failed with an `IOException` reached the outer catch, which answered Unavailable while the published, locked file stayed in neither `_holds` nor `_parked`; every other run unit then saw a live holder until the process ended (a wait spun forever, a non-waiting hold answered 51).

Re-probe: a new `ListingObserver` test seam throws from the post-publication look; before the fix the second endpoint's hold answered Held, after it Ok. Fix: the look is wrapped, the holder is given back (`GiveBack`: parked or retired) and the exception rethrown to the existing catches, so every Hold path records the holder or gives it back. Sweep: `SidecarColumnLockHost.Establish` already guards its publication with try/finally; `IHostMedium.PublishHolder` hands its holder to the caller. Test: `RegionLocksDriftTests.AHoldWhoseLookFailsAfterPublication_LeavesNoPublishedHolder` (wait and no-wait), RegionLocksDriftTests 40 passed. No diagnostic codes used.

