; ---------- My FinFET: one fin of a 2-fin nMOS, in 3D ----------
; Directions: x = source to drain, y = across the fin, z = up. z = 0 is the top of the STI oxide.
; All sizes are in um, so 0.016 means 16 nm.
; Sources: [Leti]    Barraud et al., IEDM 2017
;          [MDPI]    Electronics 2025, 14(6), 1091
;          [assumed] my own choice, not taken from a paper
(sde:clear)
(sdegeo:set-default-boolean "ABA")   ; where two blocks overlap, the newer one wins

; ---------- 1. Parameters ----------
; Fin and gate
(define Lg     0.016)    ; gate length, 16 nm                           [Leti]
(define Wfin   0.007)    ; fin width, 7 nm                              [Leti]
(define Hfin   0.043)    ; fin height above the STI, 43 nm              [Leti]
(define Pfin   0.025)    ; fin pitch, 25 nm: the width of this model    [Leti]
(define Tox    0.00067)  ; gate oxide, 0.67 nm, plain SiO2 = the EOT    [Leti]
(define Lsp    0.0042)   ; spacer width, 4.2 nm                         [Leti]
; Source and drain
(define Lsd    0.012)    ; length of each side, 12 nm                   [MDPI]
(define Wepi   0.017)    ; width of the wider source/drain block, 17 nm [assumed]
; Around the fin
(define Hgate  0.020)    ; gate metal above the fin, 20 nm              [assumed]
(define Hsti   0.050)    ; STI depth, 50 nm                             [assumed]
(define Hsub   0.030)    ; silicon kept below the STI, 30 nm            [assumed]
; Doping, per cm3
(define Nch    1e16)     ; fin, boron: almost undoped                   [MDPI]
(define Nsd    2e20)     ; source and drain, arsenic                    [MDPI]
(define Nbulk  2e18)     ; silicon below the fin, boron: stops leakage  [MDPI]
(define Ldiff  0.003)    ; how softly the source/drain doping fades, 3 nm [assumed]

; Positions worked out from the sizes above
(define Xs1  Lsd)                    ; source block ends, left spacer starts
(define Xg1  (+ Xs1 Lsp))            ; left gate edge
(define Xg2  (+ Xg1 Lg))             ; right gate edge
(define Xs2  (+ Xg2 Lsp))            ; right spacer ends, drain block starts
(define Ltot (+ Xs2 Lsd))            ; total length
(define Xmid (/ Ltot 2))
(define Yf   (/ Wfin 2))             ; side wall of the fin
(define Ye   (/ Wepi 2))             ; side of the source/drain block
(define Yp   (/ Pfin 2))             ; edge of the model, half way to the next fin
(define Ztop (+ Hfin Tox Hgate))     ; top of the gate
(define Zbot (- (+ Hsti Hsub)))      ; bottom of the silicon

; ---------- 2. Shape ----------
; Silicon wafer, the lower part of the fin, and STI oxide on both sides of it
(sdegeo:create-cuboid (position 0 (- Yp) Zbot)     (position Ltot Yp (- Hsti)) "Silicon" "R.Sub")
(sdegeo:create-cuboid (position 0 (- Yf) (- Hsti)) (position Ltot Yf 0)        "Silicon" "R.SubFin")
(sdegeo:create-cuboid (position 0 (- Yp) (- Hsti)) (position Ltot (- Yf) 0)    "Oxide"   "R.StiL")
(sdegeo:create-cuboid (position 0 Yf (- Hsti))     (position Ltot Yp 0)        "Oxide"   "R.StiR")
; Gate metal and spacers, first as full blocks
(sdegeo:create-cuboid (position Xg1 (- Yp) 0) (position Xg2 Yp Ztop) "Metal"   "R.Gate")
(sdegeo:create-cuboid (position Xs1 (- Yp) 0) (position Xg1 Yp Ztop) "Nitride" "R.SpS")
(sdegeo:create-cuboid (position Xg2 (- Yp) 0) (position Xs2 Yp Ztop) "Nitride" "R.SpD")
; Gate oxide: cuts a tunnel through gate and spacers, so nitride never touches the silicon
(sdegeo:create-cuboid (position Xs1 (- (+ Yf Tox)) 0) (position Xs2 (+ Yf Tox) (+ Hfin Tox)) "Oxide" "R.GateOx")
; The fin fills the tunnel and leaves the thin oxide on its two sides and top
(sdegeo:create-cuboid (position Xs1 (- Yf) 0) (position Xs2 Yf Hfin) "Silicon" "R.Fin")
; Source and drain blocks, wider than the fin, like the silicon grown on real FinFETs
(sdegeo:create-cuboid (position 0 (- Ye) 0)   (position Xs1 Ye Hfin)  "Silicon" "R.Source")
(sdegeo:create-cuboid (position Xs2 (- Ye) 0) (position Ltot Ye Hfin) "Silicon" "R.Drain")

; ---------- 3. Contacts ----------
(sdegeo:define-contact-set "source"    4 (color:rgb 1 0 0) "##")
(sdegeo:define-contact-set "drain"     4 (color:rgb 0 0 1) "##")
(sdegeo:define-contact-set "gate"      4 (color:rgb 0 1 0) "##")
(sdegeo:define-contact-set "substrate" 4 (color:rgb 1 1 0) "##")
; Source and drain: the whole outer end of each block. Gate: top. Substrate: bottom.
(sdegeo:set-contact (find-face-id (position 0 0 (/ Hfin 2)))    "source")
(sdegeo:set-contact (find-face-id (position Ltot 0 (/ Hfin 2))) "drain")
(sdegeo:set-contact (find-face-id (position Xmid 0 Ztop))       "gate")
(sdegeo:set-contact (find-face-id (position Xmid 0 Zbot))       "substrate")

; ---------- 4. Doping ----------
; Boron, the same everywhere inside each region
(sdedr:define-constant-profile "Const.Ch"   "BoronActiveConcentration" Nch)
(sdedr:define-constant-profile "Const.Bulk" "BoronActiveConcentration" Nbulk)
(sdedr:define-constant-profile-region "Place.Fin"    "Const.Ch"   "R.Fin")
(sdedr:define-constant-profile-region "Place.Source" "Const.Ch"   "R.Source")
(sdedr:define-constant-profile-region "Place.Drain"  "Const.Ch"   "R.Drain")
(sdedr:define-constant-profile-region "Place.SubFin" "Const.Bulk" "R.SubFin")
(sdedr:define-constant-profile-region "Place.Sub"    "Const.Bulk" "R.Sub")
; Arsenic: flat inside the source/drain block, half its value at the spacer edge,
; then fading out under the spacer (error function)
(sdedr:define-erf-profile "Erf.SD" "ArsenicActiveConcentration"
  "SymPos" Lsd "MaxVal" Nsd "Length" Ldiff "Erf" "Factor" 0.3)
; The doping enters from the two outer end planes, above the STI only
(sdedr:define-refeval-window "Plane.S" "Rectangle" (position 0 (- Yp) 0)    (position 0 Yp (+ Hfin 0.01)))
(sdedr:define-refeval-window "Plane.D" "Rectangle" (position Ltot (- Yp) 0) (position Ltot Yp (+ Hfin 0.01)))
(sdedr:define-analytical-profile-placement "Place.S" "Erf.SD" "Plane.S" "Both" "NoReplace" "Eval")
(sdedr:define-analytical-profile-placement "Place.D" "Erf.SD" "Plane.D" "Both" "NoReplace" "Eval")

; ---------- 5. Mesh: rough on purpose, we make it finer for the final numbers ----------
; Each size line is: name, largest x y z, smallest x y z
; Fin: finest at the gate oxide and where the doping changes
(sdedr:define-refinement-size "Ref.Fin" 0.001 0.0012 0.0025 0.0005 0.0002 0.0005)
(sdedr:define-refinement-function "Ref.Fin" "DopingConcentration" "MaxTransDiff" 1)
(sdedr:define-refinement-function "Ref.Fin" "MaxLenInt" "R.Fin" "R.GateOx" 0.0003 1.4 "UseRegionNames")
(sdedr:define-refinement-region "Mesh.Fin" "Ref.Fin" "R.Fin")
; Gate oxide: thin layers next to the fin
(sdedr:define-refinement-size "Ref.Ox" 0.002 0.002 0.004 0.0005 0.0003 0.0003)
(sdedr:define-refinement-function "Ref.Ox" "MaxLenInt" "R.GateOx" "R.Fin" 0.00034 1 "UseRegionNames")
(sdedr:define-refinement-region "Mesh.Ox" "Ref.Ox" "R.GateOx")
; Source and drain blocks
(sdedr:define-refinement-size "Ref.SD" 0.003 0.004 0.006 0.001 0.001 0.001)
(sdedr:define-refinement-function "Ref.SD" "DopingConcentration" "MaxTransDiff" 1)
(sdedr:define-refinement-region "Mesh.Source" "Ref.SD" "R.Source")
(sdedr:define-refinement-region "Mesh.Drain"  "Ref.SD" "R.Drain")
; Lower part of the fin
(sdedr:define-refinement-size "Ref.SubFin" 0.002 0.0025 0.004 0.001 0.001 0.001)
(sdedr:define-refinement-function "Ref.SubFin" "DopingConcentration" "MaxTransDiff" 1)
(sdedr:define-refinement-region "Mesh.SubFin" "Ref.SubFin" "R.SubFin")
; Wafer, STI, gate and spacers: coarse
(sdedr:define-refinement-size "Ref.Coarse" 0.012 0.012 0.015 0.004 0.004 0.004)
(sdedr:define-refinement-region "Mesh.Sub"  "Ref.Coarse" "R.Sub")
(sdedr:define-refinement-region "Mesh.StiL" "Ref.Coarse" "R.StiL")
(sdedr:define-refinement-region "Mesh.StiR" "Ref.Coarse" "R.StiR")
(sdedr:define-refinement-size "Ref.Gate" 0.004 0.004 0.008 0.002 0.002 0.002)
(sdedr:define-refinement-region "Mesh.Gate" "Ref.Gate" "R.Gate")
(sdedr:define-refinement-region "Mesh.SpS"  "Ref.Gate" "R.SpS")
(sdedr:define-refinement-region "Mesh.SpD"  "Ref.Gate" "R.SpD")

; ---------- 6. Build ----------
(sde:build-mesh "snmesh" "" "n@node@")
