
// Created by fizzim.pl version 5.20 on 2026:06:17 at 12:36:40 (www.fizzim.com)

// The following options were set in the be_cmd attribute and will be used unless overridden on the command line: -statevar=present -nextstatevar=futur -statenamevar=etat  -sunburst -nowarn=P3 -nowarn=I2 

module template (
  output reg OnDelai,
  output reg Refermer,
  input clk,
  input detectBarriere,
  input detectInterne,
  input finDelai,
  input passe,
  input reset
);


  // state bits
  parameter 
  EtatInit      = 3'b000, 
  Anomalie      = 3'b001, 
  DelaiAnomalie = 3'b010, 
  DelaiOk       = 3'b011, 
  Entree        = 3'b100, 
  PassageOK     = 3'b101, 
  Referme       = 3'b110, 
  Sortie        = 3'b111; 

  reg [2:0] present;
  reg [2:0] futur;

  // comb always block
  always @* begin
    futur = present; // default to hold value because implied_loopback is set
    OnDelai = 0; // default
    Refermer = 0; // default
    case (present)
      EtatInit     : if      (finDelai)                             futur = Referme;
                     else if (passe&~detectBarriere)                futur = Entree;
                     else if (passe&~detectInterne)                 futur = Sortie;
                     else if (~passe|detectBarriere|detectInterne)  futur = Anomalie;
      Anomalie     : begin
        if                   (detectBarriere&detectInterne) begin
                                                                    futur = DelaiAnomalie;
                                                                    OnDelai = 1;
        end
      end
      DelaiAnomalie: begin
        if                   (finDelai) begin
                                                                    futur = EtatInit;
                                                                    OnDelai = 1;
        end
      end
      DelaiOk      : if      (finDelai)                             futur = Referme;
      Entree       : if      (~detectInterne)                       futur = PassageOK;
                     else if (detectInterne)                        futur = Anomalie;
      PassageOK    : begin
        if                   (detectBarriere&detectInterne) begin
                                                                    futur = DelaiOk;
                                                                    OnDelai = 1;
        end
      end
      Referme      : begin
                                                                    Refermer = 1;
                                                                    futur = EtatInit;
      end
      Sortie       : if      (~detectBarriere)                      futur = PassageOK;
                     else if (detectBarriere)                       futur = Anomalie;
    endcase
  end

  // Assign reg'd outputs to state bits

  // sequential always block
  always @(posedge clk) begin
    if (reset)
      present <= EtatInit;
    else
      present <= futur;
  end

  // This code allows you to see state names in simulation
  `ifndef SYNTHESIS
  reg [103:0] etat;
  always @* begin
    case (present)
      EtatInit     : etat = "EtatInit";
      Anomalie     : etat = "Anomalie";
      DelaiAnomalie: etat = "DelaiAnomalie";
      DelaiOk      : etat = "DelaiOk";
      Entree       : etat = "Entree";
      PassageOK    : etat = "PassageOK";
      Referme      : etat = "Referme";
      Sortie       : etat = "Sortie";
      default      : etat = "XXXXXXXXXXXXX";
    endcase
  end
  `endif

endmodule
