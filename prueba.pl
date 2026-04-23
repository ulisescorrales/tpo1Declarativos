:- use_module(library(random)).
:- use_module(library(clpfd)).
state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

quien_gano(Players,R):-
	%Recibe la lista de jugadores, sin la etiqueta
	puntos_max(Players,0,R). % jugadores, temp, jugador ganador
puntos_max([],Temp,RT).
puntos_max([H|T],Temp,R):-
	%Caso: el jugador no tiene el mayor puntaje
	H=[Nombre,_,_,Escobas],
	Escobas<=Temp,
	%Sigue llamando sin cambios
	puntos_max(T,Temp,R).

puntos_max([H|T],Temp,R):-
	%Caso: El jugador tiene mayor puntaje
	%player(nombre,baraja,cartasTraidas,escobas)
	H=[Nombre,_,_,Escobas],
	%TODO: no contempla empate
	Escobas>Temp,
	Temp2 is Escobas,
	puntos_max(T,Temp2,Nombre).


% jugar_mesa(Baraja,CartasMesa):-
% 	elegir_baraja(Cartas,Resto),
% 	elegir_
%Elimina una carta de la baraja
elegir_baraja(Cartas,Resto):-
	elegir(Elegida,Cartas),
	subtract(Cartas,[Elegida],Resto).

elegir(Elegida2,Opciones):-
	elegir_opcion(Elegida,Opciones,Resultado),
	resultado_opcion(Elegida,Elegida2,Opciones,Resultado).
resultado_opcion(Elegida,Elegida2,Opciones,Resultado):-
	Resultado,
	format("Opción elegida: ~w~n",[Elegida]),
	Elegida2 = Elegida
	.
resultado_opcion(Elegida,Elegida2,Opciones,Resultado):-
	\+ Resultado,
	format("Opción incorrecta, vuelva a intentar.~n",[]),
	elegir(Elegida2,Opciones).
elegir_opcion(Elegida,Opciones,Resultado):-
	format("Opciones ~w~n",[Opciones]),
	read(Elegida),
	Resultado = member(Elegida,Opciones)
	.


%Verifica combinación de carta si suma 15
sumaPuntoPorQuince(X):-
	suma15(X,0).
suma15([],15).
suma15([H|T],Temp):-
	Temp2 is Temp + H,
	suma15(T,Temp2).

esMenorAQuince([],Temp,true).
esMenorAQuince(Cards,Temp,false):-
	Cards = [Carta|Rest],
	Temp2 is Temp+Carta,
	Temp2 >= 15,
	format("Elegidos es mayor a 15.~n",[])
	.
esMenorAQuince(Cards,Temp,R):-
	Cards = [Carta|Rest],
	Temp2 is Temp+Carta,
	Temp2 < 15,
	esMenorAQuince(Rest,Temp2,R)
	.

jugar_jugador(CartasJugador,CartasMesa)-->
	reset_jugador,
	elegir_opciones(CartasJugador),
	elegir_cartas_mesa(CartasMesa).

reset_jugador -->
	state(S0,[]).

member2(Elem,Lista,false):-
	\+ member(Elem,Lista),
	format("No existe carta elegida, intente nuevamente.~n",[])
	.
member2(Elem,Lista,true):-
	member(Elem,Lista).
elegir_cartas_mesa(CartasMesa) -->
	%La cadena de entrada es la lista de cartas elegidas + cartaJugador
	state(S0,S),
	{
		format("Elija cartas en la mesa: ~w~n",[CartasMesa]),
		read(CartaElegida),
		member2(CartaElegida,CartasMesa,EsMiembro),
		EsMiembro,
		S=[CartaElegida|S0],
		%Hasta aquí solo suma cartas hasta sobrepasar 15 o igualar
		esMenorAQuince(S,0,R),
		R,
		format("Elegidas: ~w~n",[S]),
		subtract(CartasMesa,[CartaElegida],CartasMesa2)
	},
	elegir_cartas_mesa(CartasMesa2)
	.
elegir_cartas_mesa(CartasMesa) -->
	elegir_cartas_mesa(CartasMesa).

elegir_opciones(Opciones)--> 
	state(S0,S)
	,{
	format("Opciones ~w~n",[Opciones]),
	read(Elegida),
	member(Elegida,Opciones),
	format("Opción elegida: ~w~n",[Elegida]),
	S=[Elegida]
	}.
elegir_opciones(Opciones) --> {format("Opción incorrecta, intente nuevamente ~n",[])},elegir_opciones(Opciones).

leer(read(A)):-
	A=a,
	format("hola~n",[]).
% listar(Lista1,R):-
