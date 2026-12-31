* ---------- Id-Vg of my nanosheet device (3D, 3 sheets) at two drain voltages: 0.05 and 0.7 V ----------
* Same models, voltages and numbers as my FinFET, so the two devices can be compared directly.
* Version 2: the first run got stuck at gate = 0.69 V. Only the solver settings (Math), the step sizes
* and the order of the two curves are changed. Physics, voltages and accuracy (Digits) are the same.
* Sources: [Leti]    Barraud et al., IEDM 2017
*          [MDPI]    Electronics 2025, 14(6), 1091
*          [PMC]     PMC9565639, nanosheet and FinFET study matched to TSMC 5 nm
*          [SISPAD]  SISPAD 2024 paper 40, nanosheet simulation
*          [assumed] my own choice, not taken from a paper

File {
  Grid    = "@tdr@"
  Plot    = "@tdrdat@"
  Current = "@plot@"
  Output  = "@log@"
}

* DistResist = contact resistance of source and drain, 1e-9 ohm cm2   [PMC]
Electrode {
  { Name = "source"    Voltage = 0.0 DistResist = 1e-9 }
  { Name = "drain"     Voltage = 0.0 DistResist = 1e-9 }
  { Name = "gate"      Voltage = -0.2 }
  { Name = "substrate" Voltage = 0.0 }
}

* Fermi:             correct electron statistics at the very high source/drain doping
* eQuantumPotential: quantum correction, keeps electrons a little away from the oxide   [PMC, SISPAD]
* PhuMob:            mobility against doping                                            [SISPAD]
* Enormal:           mobility loss at the oxide surface                                 [SISPAD]
* HighFieldSaturation: electrons reach a top speed at high field                        [PMC, SISPAD]
* All models use the Sentaurus default numbers. Nothing is fitted yet.
Physics {
  Fermi
  EffectiveIntrinsicDensity( OldSlotboom )
  Mobility( PhuMob HighFieldSaturation Enormal )
  eQuantumPotential
}

* Gate work function in eV, a column in the Workbench table. Start value 4.41   [MDPI]
* It is tuned later so that FinFET and nanosheet get the same Ioff
Physics ( Material = "Metal" ) {
  MetalWorkfunction ( Workfunction = @WF@ )
}

Plot {
  eDensity hDensity Potential ElectricField/Vector
  eCurrent/Vector eMobility eVelocity eQuasiFermi eQuantumPotential
  Doping DonorConcentration AcceptorConcentration
  ConductionBand ValenceBand
}

* ILS = a solver that needs much less memory than the usual one, good for 3D.
* set (24) makes it solve each step more exactly than the default does (new in version 2)
* RefDens: steadies the high-field mobility where there are almost no electrons (new in version 2)
* CNormPrint: writes in the log where the largest error is, so a stuck step can be traced (new in version 2)
Math {
  Method = ILS ( set = 24 )
  ILSrc = "set (24) {
    iterative(gmres(100), tolrel=1e-10, tolunprec=1e-4, tolabs=0, maxit=200);
    preconditioning(ilut(1e-4,-1), right);
    ordering(symmetric=nd, nonsymmetric=mpsilst);
    options(compact=yes, linscale=0, refineresidual=10, verbose=0);
  };"
  Number_of_Threads = 4
  Extrapolate
  RelErrControl
  Digits = 5
  Iterations = 15
  Notdamped = 100
  RefDens_eGradQuasiFermi_ElectricField_HFS = 1e8
  CNormPrint
  AutoNPMinStepFactor = 0
}

* Only electrons are solved: they carry the current of an nMOS. This saves memory and time.
Solve {
  * 1. Starting solution, gate at -0.2 V, saved so both curves start from it
  NewCurrentPrefix = "init_"
  Coupled ( Iterations = 100 LineSearchDamping = 1e-4 ) { Poisson eQuantumPotential }
  Coupled ( Iterations = 100 ) { Poisson Electron eQuantumPotential }
  Save ( FilePrefix = "n@node@_init" )

  * 2. High drain curve first, because Ioff and Ion come from it: drain at 0.7 V, gate from -0.2 to 0 V
  NewCurrentPrefix = "rampSat_"
  Quasistationary ( InitialStep = 0.02 Increment = 1.4 Decrement = 2
    MinStep = 1e-5 MaxStep = 0.15
    Goal { Name = "drain" Voltage = 0.7 } )
    { Coupled { Poisson Electron eQuantumPotential } }
  NewCurrentPrefix = "IdVgSat_"
  Quasistationary ( InitialStep = 0.1 Increment = 1.4 Decrement = 2
    MinStep = 1e-5 MaxStep = 0.17
    Goal { Name = "gate" Voltage = 0.0 } )
    { Coupled { Poisson Electron eQuantumPotential } }
  * Picture of the device when it is off, to see where the leakage flows (sheets or silicon base)
  Plot ( FilePrefix = "n@node@_off" )
  * Same curve goes on: gate from 0 to 0.5 V, then to 0.7 V in smaller steps (about 10 mV)
  Quasistationary ( InitialStep = 0.04 Increment = 1.4 Decrement = 2
    MinStep = 1e-4 MaxStep = 0.07
    Goal { Name = "gate" Voltage = 0.5 } )
    { Coupled { Poisson Electron eQuantumPotential } }
  Quasistationary ( InitialStep = 0.05 Increment = 1.4 Decrement = 2
    MinStep = 1e-3 MaxStep = 0.05
    Goal { Name = "gate" Voltage = 0.7 } )
    { Coupled { Poisson Electron eQuantumPotential } }
  * Picture of the device when it is fully on
  Plot ( FilePrefix = "n@node@_on" )

  * 3. Low drain curve: drain at 0.05 V, then gate from -0.2 to 0.5 V and on to 0.7 V
  Load ( FilePrefix = "n@node@_init" )
  NewCurrentPrefix = "rampLin_"
  Quasistationary ( InitialStep = 0.2 MinStep = 1e-4 MaxStep = 1
    Goal { Name = "drain" Voltage = 0.05 } )
    { Coupled { Poisson Electron eQuantumPotential } }
  NewCurrentPrefix = "IdVgLin_"
  Quasistationary ( InitialStep = 0.025 Increment = 1.4 Decrement = 2
    MinStep = 1e-4 MaxStep = 0.05
    Goal { Name = "gate" Voltage = 0.5 } )
    { Coupled { Poisson Electron eQuantumPotential } }
  Quasistationary ( InitialStep = 0.05 Increment = 1.4 Decrement = 2
    MinStep = 1e-3 MaxStep = 0.05
    Goal { Name = "gate" Voltage = 0.7 } )
    { Coupled { Poisson Electron eQuantumPotential } }
}
