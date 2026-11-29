`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    08:11:46 06/17/2026 
// Design Name: 
// Module Name:    Passage 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////

module Passage (
	output Refermer,
	input  clk,
	input  reset,
	input  passe,
	input  detectInterne,
	input  detectBarriere
);

	//Signaux internes
	wire OnDelai;
	wire finDelai;
	
	//Instance de l'AutoPassage (module "template")
	template AutoPassage (
		.Refermer		(Refermer),
		.OnDelai			(OnDelai),
		.clk				(clk),
		.detectBarriere(detectBarriere),
		.detectInterne (detectInterne),
		.finDelai		(finDelai),
		.passe			(passe),
		.reset			(reset)
);

	// Instance du Temporisateur
	Temporisateur #(
	.COMPTAGE(10),
	.REDEC(1'b0)
	) Temporisateur (
		.Duree (),
		.Fin 	 (finDelai),
		.clk	 (clk),
		.debut (OnDelai),
		.enable(1'b1),   // VCC
		.reset (reset)
);		
	
endmodule
