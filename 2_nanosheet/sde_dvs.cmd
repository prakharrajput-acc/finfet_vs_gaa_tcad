; ---------- My gate-all-around nMOS: 3 stacked nanosheets, in 3D ----------
; Directions: x = source to drain, y = across the sheets, z = up. z = 0 is the top of the STI oxide.
; All sizes are in um, so 0.016 means 16 nm.
; Same rules as my FinFET, so that the comparison is fair.
; Sources: [Leti]    Barraud et al., IEDM 2017
;          [MDPI]    Electronics 2025, 14(6), 1091
;          [assumed] my own choice, not taken from a paper
(sde:clear)
(sdegeo:set-default-boolean "ABA")   ; where two blocks overlap, the newer one wins

; ---------- 1. Parameters ----------
; Sheets and gate
(define Lg     0.016)    ; gate length, 16 nm                           [Leti]
(define Wsh    0.032)    ; sheet width, 32 nm                           [Leti]
(define Tsh    0.0063)   ; sheet thickness, 6.3 nm                      [Leti]
(define Tgap   0.008)    ; gap between two sheets, 8 nm                 [Leti]
(define Tbot   0.008)    ; gap below the bottom sheet, 8 nm             [assumed]
(define Tox    0.00067)  ; gate oxide, 0.67 nm, plain SiO2 = the EOT    [Leti]
(define Lsp    0.0042)   ; spacer width, 4.2 nm                         [Leti]
; Source and drain
(define Lsd    0.012)    ; length of each side, 12 nm                   [MDPI]
(define Wepi   0.042)    ; source/drain block, 5 nm wider than the sheet on each side, as in the FinFET [assumed]
; Around the sheets
(define Wmod   0.050)    ; width of the model, 50 nm = 2 FinFET pitches [assumed]
(define Hgate  0.020)    ; gate metal above the top sheet, 20 nm        [assumed]
(define Hsti   0.050)    ; STI depth, 50 nm                             [assumed]
(define Hsub   0.030)    ; silicon kept below the STI, 30 nm            [assumed]
; Doping, per cm3
(define Nch    1e16)     ; sheets, boron: almost undoped                [MDPI]
(define Nsd    2e20)     ; source and drain, arsenic                    [MDPI]
(define Nbulk  2e18)     ; silicon below the sheets, boron: stops leakage [MDPI]
(define Ldiff  0.003)    ; how softly the source/drain doping fades, 3 nm [assumed]

; Positions worked out from the sizes above
(define Xs1  Lsd)                    ; source block ends, left spacer starts
(define Xg1  (+ Xs1 Lsp))            ; left gate edge
(define Xg2  (+ Xg1 Lg))             ; right gate edge
(define Xs2  (+ Xg2 Lsp))            ; right spacer ends, drain block starts
(define Ltot (+ Xs2 Lsd))            ; total length
(define Xmid (/ Ltot 2))
(define Yw   (/ Wsh 2))              ; side wall of the sheets
(define Ye   (/ Wepi 2))             ; side of the source/drain block
(define Yp   (/ Wmod 2))             ; edge of the model
(define Z1b  Tbot)                   ; sheet 1 (lowest): bottom and top
(define Z1t  (+ Z1b Tsh))
(define Z2b  (+ Z1t Tgap))           ; sheet 2 (middle): bottom and top
(define Z2t  (+ Z2b Tsh))
(define Z3b  (+ Z2t Tgap))           ; sheet 3 (highest): bottom and top
(define Z3t  (+ Z3b Tsh))            ; 42.9 nm, almost the 43 nm of the fin
(define Ztop (+ Z3t Tox Hgate))      ; top of the gate
(define Zbot (- (+ Hsti Hsub)))      ; bottom of the silicon

; ---------- 2. Shape ----------
; Silicon wafer, the silicon base under the sheets, and STI oxide on both sides of it
(sdegeo:create-cuboid (position 0 (- Yp) Zbot)     (position Ltot Yp (- Hsti)) "Silicon" "R.Sub")
(sdegeo:create-cuboid (position 0 (- Yw) (- Hsti)) (position Ltot Yw 0)        "Silicon" "R.Base")
(sdegeo:create-cuboid (position 0 (- Yp) (- Hsti)) (position Ltot (- Yw) 0)    "Oxide"   "R.StiL")
(sdegeo:create-cuboid (position 0 Yw (- Hsti))     (position Ltot Yp 0)        "Oxide"   "R.StiR")
; Gate metal and spacers, first as full blocks
(sdegeo:create-cuboid (position Xg1 (- Yp) 0) (position Xg2 Yp Ztop) "Metal"   "R.Gate")
(sdegeo:create-cuboid (position Xs1 (- Yp) 0) (position Xg1 Yp Ztop) "Nitride" "R.SpS")
(sdegeo:create-cuboid (position Xg2 (- Yp) 0) (position Xs2 Yp Ztop) "Nitride" "R.SpD")
; Thin oxide on top of the silicon base, so the gate metal never touches it
(sdegeo:create-cuboid (position Xs1 (- (+ Yw Tox)) 0) (position Xs2 (+ Yw Tox) Tox) "Oxide" "R.BaseOx")
; Gate oxide: cuts three tunnels through gate and spacers, one for each sheet
(sdegeo:create-cuboid (position Xs1 (- (+ Yw Tox)) (- Z1b Tox)) (position Xs2 (+ Yw Tox) (+ Z1t Tox)) "Oxide" "R.GateOx1")
(sdegeo:create-cuboid (position Xs1 (- (+ Yw Tox)) (- Z2b Tox)) (position Xs2 (+ Yw Tox) (+ Z2t Tox)) "Oxide" "R.GateOx2")
(sdegeo:create-cuboid (position Xs1 (- (+ Yw Tox)) (- Z3b Tox)) (position Xs2 (+ Yw Tox) (+ Z3t Tox)) "Oxide" "R.GateOx3")
; The sheets fill the tunnels and leave the thin oxide on all four sides
(sdegeo:create-cuboid (position Xs1 (- Yw) Z1b) (position Xs2 Yw Z1t) "Silicon" "R.Sheet1")
(sdegeo:create-cuboid (position Xs1 (- Yw) Z2b) (position Xs2 Yw Z2t) "Silicon" "R.Sheet2")
(sdegeo:create-cuboid (position Xs1 (- Yw) Z3b) (position Xs2 Yw Z3t) "Silicon" "R.Sheet3")
; Source and drain blocks: one on each side, joined to all three sheets
(sdegeo:create-cuboid (position 0 (- Ye) 0)   (position Xs1 Ye Z3t)  "Silicon" "R.Source")
(sdegeo:create-cuboid (position Xs2 (- Ye) 0) (position Ltot Ye Z3t) "Silicon" "R.Drain")

; ---------- 3. Contacts ----------
(sdegeo:define-contact-set "source"    4 (color:rgb 1 0 0) "##")
(sdegeo:define-contact-set "drain"     4 (color:rgb 0 0 1) "##")
(sdegeo:define-contact-set "gate"      4 (color:rgb 0 1 0) "##")
(sdegeo:define-contact-set "substrate" 4 (color:rgb 1 1 0) "##")
; Source and drain: the whole outer end of each block. Gate: top. Substrate: bottom.
(sdegeo:set-contact (find-face-id (position 0 0 (/ Z3t 2)))    "source")
(sdegeo:set-contact (find-face-id (position Ltot 0 (/ Z3t 2))) "drain")
(sdegeo:set-contact (find-face-id (position Xmid 0 Ztop))      "gate")
(sdegeo:set-contact (find-face-id (position Xmid 0 Zbot))      "substrate")

; ---------- 4. Doping ----------
; Boron, the same everywhere inside each region
(sdedr:define-constant-profile "Const.Ch"   "BoronActiveConcentration" Nch)
(sdedr:define-constant-profile "Const.Bulk" "BoronActiveConcentration" Nbulk)
(sdedr:define-constant-profile-region "Place.Sheet1" "Const.Ch"   "R.Sheet1")
(sdedr:define-constant-profile-region "Place.Sheet2" "Const.Ch"   "R.Sheet2")
(sdedr:define-constant-profile-region "Place.Sheet3" "Const.Ch"   "R.Sheet3")
(sdedr:define-constant-profile-region "Place.Source" "Const.Ch"   "R.Source")
(sdedr:define-constant-profile-region "Place.Drain"  "Const.Ch"   "R.Drain")
(sdedr:define-constant-profile-region "Place.Base"   "Const.Bulk" "R.Base")
(sdedr:define-constant-profile-region "Place.Sub"    "Const.Bulk" "R.Sub")
; Arsenic: flat inside the source/drain block, half its value at the spacer edge,
; then fading out under the spacer (error function). Same as the FinFET.
(sdedr:define-erf-profile "Erf.SD" "ArsenicActiveConcentration"
  "SymPos" Lsd "MaxVal" Nsd "Length" Ldiff "Erf" "Factor" 0.3)
; The doping enters from the two outer end planes, above the STI only
(sdedr:define-refeval-window "Plane.S" "Rectangle" (position 0 (- Yp) 0)    (position 0 Yp (+ Z3t 0.01)))
(sdedr:define-refeval-window "Plane.D" "Rectangle" (position Ltot (- Yp) 0) (position Ltot Yp (+ Z3t 0.01)))
(sdedr:define-analytical-profile-placement "Place.S" "Erf.SD" "Plane.S" "Both" "NoReplace" "Eval")
(sdedr:define-analytical-profile-placement "Place.D" "Erf.SD" "Plane.D" "Both" "NoReplace" "Eval")

; ---------- 5. Mesh: same sizes as the FinFET, turned to follow the flat sheets ----------
; Each size line is: name, largest x y z, smallest x y z
; Sheets: finest at the gate oxide and where the doping changes
(sdedr:define-refinement-size "Ref.Sheet" 0.002 0.004 0.00175 0.0005 0.0005 0.0003)
(sdedr:define-refinement-function "Ref.Sheet" "DopingConcentration" "MaxTransDiff" 1)
(sdedr:define-refinement-function "Ref.Sheet" "MaxLenInt" "R.Sheet1" "R.GateOx1" 0.0004 1.6 "UseRegionNames")
(sdedr:define-refinement-function "Ref.Sheet" "MaxLenInt" "R.Sheet2" "R.GateOx2" 0.0004 1.6 "UseRegionNames")
(sdedr:define-refinement-function "Ref.Sheet" "MaxLenInt" "R.Sheet3" "R.GateOx3" 0.0004 1.6 "UseRegionNames")
(sdedr:define-refinement-region "Mesh.Sheet1" "Ref.Sheet" "R.Sheet1")
(sdedr:define-refinement-region "Mesh.Sheet2" "Ref.Sheet" "R.Sheet2")
(sdedr:define-refinement-region "Mesh.Sheet3" "Ref.Sheet" "R.Sheet3")
; Gate oxide: thin layers next to the sheets
(sdedr:define-refinement-size "Ref.Ox" 0.002 0.004 0.002 0.0005 0.0003 0.0003)
(sdedr:define-refinement-function "Ref.Ox" "MaxLenInt" "R.GateOx1" "R.Sheet1" 0.00034 1 "UseRegionNames")
(sdedr:define-refinement-function "Ref.Ox" "MaxLenInt" "R.GateOx2" "R.Sheet2" 0.00034 1 "UseRegionNames")
(sdedr:define-refinement-function "Ref.Ox" "MaxLenInt" "R.GateOx3" "R.Sheet3" 0.00034 1 "UseRegionNames")
(sdedr:define-refinement-function "Ref.Ox" "MaxLenInt" "R.BaseOx"  "R.Base"   0.00034 1 "UseRegionNames")
(sdedr:define-refinement-region "Mesh.Ox1"    "Ref.Ox" "R.GateOx1")
(sdedr:define-refinement-region "Mesh.Ox2"    "Ref.Ox" "R.GateOx2")
(sdedr:define-refinement-region "Mesh.Ox3"    "Ref.Ox" "R.GateOx3")
(sdedr:define-refinement-region "Mesh.BaseOx" "Ref.Ox" "R.BaseOx")
; Source and drain blocks
(sdedr:define-refinement-size "Ref.SD" 0.003 0.006 0.004 0.001 0.001 0.001)
(sdedr:define-refinement-function "Ref.SD" "DopingConcentration" "MaxTransDiff" 1)
(sdedr:define-refinement-region "Mesh.Source" "Ref.SD" "R.Source")
(sdedr:define-refinement-region "Mesh.Drain"  "Ref.SD" "R.Drain")
; Silicon base: fine only at its top, because the gate also sits on it there
(sdedr:define-refinement-size "Ref.Base" 0.004 0.006 0.008 0.001 0.001 0.0004)
(sdedr:define-refinement-function "Ref.Base" "DopingConcentration" "MaxTransDiff" 1)
(sdedr:define-refinement-function "Ref.Base" "MaxLenInt" "R.Base" "R.BaseOx" 0.0005 1.8 "UseRegionNames")
(sdedr:define-refinement-region "Mesh.Base" "Ref.Base" "R.Base")
; Wafer, STI, gate and spacers: coarse
(sdedr:define-refinement-size "Ref.Coarse" 0.012 0.012 0.015 0.004 0.004 0.004)
(sdedr:define-refinement-region "Mesh.Sub"  "Ref.Coarse" "R.Sub")
(sdedr:define-refinement-region "Mesh.StiL" "Ref.Coarse" "R.StiL")
(sdedr:define-refinement-region "Mesh.StiR" "Ref.Coarse" "R.StiR")
(sdedr:define-refinement-size "Ref.Gate" 0.004 0.008 0.004 0.002 0.002 0.002)
(sdedr:define-refinement-region "Mesh.Gate" "Ref.Gate" "R.Gate")
(sdedr:define-refinement-region "Mesh.SpS"  "Ref.Gate" "R.SpS")
(sdedr:define-refinement-region "Mesh.SpD"  "Ref.Gate" "R.SpD")

; ---------- 6. Build ----------
(sde:build-mesh "snmesh" "" "n@node@")
