extends CharacterBody2D

enum TuxStates
{
	SMALL,
	BIG,
	FIRE
}

var facing_direction = 0
var current_state:TuxStates = TuxStates.SMALL
