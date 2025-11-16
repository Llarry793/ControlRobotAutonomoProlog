/*
 *	Oscar Herreros y Diego Catalan
 *
 */

:-[firerobot].

/* Predicates that this particular agent will use */
:-dynamic fact/1.
:-dynamic fire/1.
:-dynamic obstacles/1.
:-dynamic world_size/1.

/* Usually, we want all of them clean before starting... */
things_to_vanish([(fact,1),(fire,1),(obstacles,1),(world_size,1)]).

/* Facts that we want to be true before starting... */
initial_facts([at_start]).

/* This is the list of action that will be executed sequentially at the beginning of each cycle, even before than the test
   of the conditions in the LHS, so if these actions change the conditions, rule firing will be altered accordingly. 
   The actions must be prolog predicates to be invoked without arguments. */
starting_actions([read_sensors]).

/* Now, two things you must know:

   When the rule interpreter starts, the fact 'fact(at_start)' exists in the database so the condition
   at_start will succeed.
   Use it to set things up in one rule (the first to be applied) and then, erase it if you want (you SHOULD want...).

   Also, don't forget to add to the RHS of at least one rule the action insert(at_end) to
   let the robot (and the program) stop. Otherwise, your program will run forever... 
*/

rule stop:
  [1: at_end]
  ==>
  [do([stop])].

rule suicide:
  [1: sensor(batt,dead)]
  ==>
  [insert(at_end)].

rule init:
  [1: at_start]
  ==>
  [eliminate(1),
   true_as_is(world_size(10)),
   true_as_is(obstacles([[2,3],[7,8],[6,3]])),
   insert(no_fire)
  ].

/* REGLAS DE COMPORTAMIENTO */
/*
Cuando la bateria esta baja, se encuentra en las casillas negras, apunta a una casilla negra 
-->mueve hacia delante
*/
rule bateriaBaja1:
	[1:sensor(batt,low),
	 2:sensor(cell,black),
	 3:sensor(light,dark),
	 4:sensor(prox,false)]
	 ==>
	 [do([fwd])].
/*
Cuando la bateria esta baja, se encuentra en las casillas negras, apunta a un obstaculo
-->se da la vuelta
*/
rule bateriaBaja2:
	[1:sensor(batt,low),
	 2:sensor(cell,black),
	 3:sensor(light,dark),
	 4:sensor(prox,true)]
	 ==>
	 [do([turnR,turnR])].
/*
Cuando la bateria esta baja, se encuentra en las casillas negras y apunta a una casilla blanca
-->gira a la derecha
*/
rule bateriaBaja3:
	[1:sensor(batt,low),
	 2:sensor(cell,black),
	 3:sensor(light,normal),
	 4:sensor(prox,false)]
	 ==>
	 [do([turnR])].
/*
Cuando la bateria esta baja, se encuentra en las casillas normales y no apunta a un obstaculo
-->avanza
*/
rule bateriaBaja4:
	[1:sensor(batt,low),
	 2:sensor(cell,normal),
	 3:sensor(prox,false)]
	 ==>
	 [do([fwd])].
/*
Cuando la bateria esta baja, se encuentra en las casillas normales y apunta a un obstaculo
-->gira a la derecha
*/
rule bateriaBaja5:
	[1:sensor(batt,low),
	 2:sensor(cell,normal),
	 3:sensor(prox,true)]
	 ==>
	 [do([turnR])].

/*
	Si esta en la base y la temperatura es equal, avanza, gira y avanza
	(para salir de la base)
*/
rule salirBase:
	[1:sensor(cell,base)]
	 ==>
	 [do([fwd,turnL,fwd])].
	 
/*
	Si apunta hacia el calor y tiene delante una pared o una baldosa negra --> avanza
*/
rule negrasDelante:
	[1:sensor(light,dark),
	 2:sensor(temp,up)]
	 ==>
	 [do([fwd])].
	 
/*
	Si apunta hacia el "equal" y tiene delante una pared o una baldosa negra --> gira derecha
*/
rule negrasDerecha:
	[1:sensor(light,dark),
	 2:sensor(temp,equal)]
	 ==>
	 [do([turnR])].
	 
/*
	Si apunta hacia el frio, tiene delante una pared o una baldosa negra y la bateria no esta baja--> se da la vuelta y avanza
*/
rule negrasAtras:
	[1:sensor(temp,down),
	 2:sensor(light,dark),
	 3:sensor(batt,notequal(low))]
	 ==>
	 [do([turnL,turnL, fwd])].	
	 
/*
	Si apunta hacia el frio, tiene delante una baldosa normal y la bateria no esta baja--> se da la vuelta
*/
rule blancaAtras:
	[1:sensor(light,normal),
	 2:sensor(temp,down),
	 3:sensor(batt,notequal(low))]
	 ==>
	 [do([turnL,turnL])].
/*
	 Si apunta hacia el calor, tiene delante una baldosa normal, no tiene obstaculos delante y la bateria no esta baja--> avanza
*/
rule blancaDelante:
	[1:sensor(light,normal),
	 2:sensor(temp,up),
	 3:sensor(prox,false),
	 4:sensor(batt,notequal(low))]
	 ==>
	 [do([fwd])].
/*
	Cuando apunta a una casilla normal y hacia "equal" --> gira a la izquierda
*/
rule blancaDerecha:
	[1:sensor(light,normal),
	 2:sensor(temp,equal)]
	 ==>
	 [do([turnL])].
	 
/*
	Si no tiene nada delante y apunta a una casilla normal, avanza 
*/
rule forward1:
  [1: sensor(prox,false),
   2: sensor(light,normal)]
  ==>
  [do([fwd])].
  
/*
	Cuando detecte un obstaculo, lo intenta evitar
*/
rule evitarObstaculo:
	[1:sensor(prox,true)]
	==>
	[do([turnR,fwd,turnL,fwd])].
	
	
/*
	Si detecta un fuego, lo apaga
*/ 
rule apagaFuego:
	[1:sensor(temp,up),
	 2:sensor(light,bright)]
	 ==>
	 [do([put-out])].
