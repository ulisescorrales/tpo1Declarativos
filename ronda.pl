:- use_module(library(random)).
:- use_module(library(clpfd)).
state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

card(Suite-Number) :-
    member(Suite, [oro, espada, basto, copa]),
    member(Number, [rey, caballo, sota, 7, 6, 5, 4, 3, 2, as]).
%Nombre de cartas disponibles

%Puntaje de cada carta
card_score(_-as,1).
card_score(_-X,X):-member(X,[7,6,5,4,3,2]).
card_score(_-sota,8).
card_score(_-caballo,9).
card_score(_-rey,10).



jugar_jugador(CartasMesa,Player,CartasMesa2,Player2)-->
	{
		Player=[Nombre,_,_,_],
		format("-------------------------------~n"),
		format("Turno de ~w~n",[Nombre])
	},
	reset_jugador(CartasMesa,Player,CartasMesa2,Player2),
	elegir_carta_baraja(CartasMesa,Player,CartasMesa2,Player2),
	opcion_carta_baraja(CartasMesa,Player,CartasMesa2,Player2).
reset_jugador(CartasMesa,_,_,_) -->
	%Estado inicial del turno del jugador
	% state(J0,[opcionElegida(_),cartasElegidas([_])]).
	state(_,[cartasMesa(CartasMesa),opcionElegida(_),cartaElegidaBaraja(_)]),
	{
		format("Cartas en la mesa disponibles: ~w~n",[CartasMesa])
	}
	.
elegir_carta_baraja(_,Player,_,_)-->
	state(J0,J),
	{
		Player=[_,Baraja,_,_],
		format("Elige carta de la baraja: ~w~n",[Baraja]),
		read(Opcion),
		member(Opcion,Baraja),
		select(cartaElegidaBaraja(_),J0,J1),
		J=[cartasElegidas([Opcion]),cartaElegidaBaraja(Opcion)|J1],
		format("Carta elegida: ~w~n",[Opcion])
	}.
elegir_carta_baraja(C,P,C2,P2)-->
	{
		format("Carta invalida, vuelva a intentarlo~n",[])
	},
	elegir_carta_baraja(C,P,C2,P2).
opcion_carta_baraja(C,P,C2,P2) -->
	state(J0,J),
	{
		format("Eliga una opcion:~n"),
		format("t para tirar~n"),
		format("m para elegir cartas de la mesa~n"),
		format("a para elegir otra carta de la baraja~n"),
		read(Opcion),
		select(opcionElegida(_),J0,J1),
		J=[opcionElegida(Opcion)|J1]
	},
	evaluar_opcion_elegida(C,P,C2,P2)
	.
% opcion_carta_baraja(C,P,C2,P2) --> opcion_carta_baraja(C,P,C2,P2).
evaluar_opcion_elegida(C,P,C2,P2) -->
	state(J),
	{
		member(opcionElegida(Opcion),J),
		\+ member(Opcion,[t,m,a]),
		format("Opcion incorrecta: ~w~n",[J])
	},
	opcion_carta_baraja(C,P,C2,P2)
	.
evaluar_opcion_elegida(C,P,C2,P2) -->
	state(J),
	{
		format("Empezar a tirar mesa~n"),
		% format("J: ~w~n",[J]),
		member(opcionElegida(t),J)
	},
	tirar_mesa(C,P,C2,P2)
	.
evaluar_opcion_elegida(C,P,C2,P2) -->
	state(J0),
	{
		member(opcionElegida(Opcion),J0),
		Opcion = a,
		format("Opcion elegida: abortar, ~w~n",[Opcion])
	},
	jugar_jugador(C,P,C2,P2)
	.
evaluar_opcion_elegida(C,P,C2,P2) -->
	state(J),
	{
		member(opcionElegida(Opcion),J),
		Opcion=m
	},
	elegir_cartas_mesa(C,P,C2,P2)
	.
tirar_mesa(C,P,C2,P2)-->
	state(J0),
	{
		member(cartasElegidas(X),J0),
		length(X,1),
		% format("Tirando mesa~n"),
		append(X,C,C2),
		P=[Name,Baraja,Traidas,Puntos],
		subtract(Baraja,X,Baraja2),
		P2=[Name,Baraja2,Traidas,Puntos]
		% ,format("Fin tirar mesa~n")
		}.
elegir_cartas_mesa(C,P,C2,P2)-->
	state(J0),
	{
		member(cartasMesa(CartasMesa),J0),
		length(CartasMesa,L),
		L=0,
		format("No hay mas cartas en la mesa para tomar y no sumaron 15. ~n")
	},
	jugar_jugador(C,P,C2,P2)
	.
elegir_cartas_mesa(C,P,C2,P2) -->
	%La cadena de entrada es la lista de cartas elegidas + cartaJugador
	state(S0,S),
	{
		select(opcionElegida(_),S0,S1),
		member(cartasMesa(CartasMesa),S1),
		format("Elija cartas en la mesa: ~w, a para volver a elegir a elegir una carta de la baraja~n",[CartasMesa]),
		read(CartaElegida),
		S=[opcionElegida(CartaElegida)|S1]
		% ,format("S: ~w~n",[S])
	},
	evaluar_opcion_cartas_mesa(C,P,C2,P2)
	.

evaluar_opcion_cartas_mesa(C,P,C2,P2)-->
	%Caso: carta candidata
	state(J0),
	{
		member(opcionElegida(CartaElegida),J0),
		member(cartasMesa(CartasMesa),J0),
		member(CartaElegida,CartasMesa),
		format("Carta elegida: ~w~n",[CartaElegida])
	},
	evaluar_sumatoria(C,P,C2,P2)
	.
evaluar_opcion_cartas_mesa(C,P,C2,P2)-->
	%Caso carta incorrecta
	state(J),
	{
		member(opcionElegida(CartaElegida),J),
		member(cartasMesa(CartasMesa),J),
		\+member(CartaElegida,[a|CartasMesa]),
		format("Opcion incorrecta, vuelva a intentarlo~n")
	},
	elegir_cartas_mesa(C,P,C2,P2).
evaluar_opcion_cartas_mesa(C,P,C2,P2)-->
	%Caso abortar, resetear
	state(J),
	{
		member(opcionElegida(Opcion),J),
		Opcion=a,
		format("Reiniciar~n")
	},
	jugar_jugador(C,P,C2,P2).
evaluar_sumatoria(C,P,C2,P2)-->
	%Caso: menor a 15, seguir eligiendo cartas
	state(J0,J),
	{
		member(opcionElegida(CartaElegida),J0),
		select(cartasElegidas(Elegidas),J0,J1),
		select(cartasMesa(CartasMesa),J1,J2),
		TempElegidas=[CartaElegida|Elegidas],
		sumatoria(TempElegidas,R),
		R<15,
		subtract(CartasMesa,[CartaElegida],CartasMesa2),

		J=[cartasElegidas(TempElegidas),cartasMesa(CartasMesa2)|J2],
		format("Las cartas eligidas suman Seguir ~w puntos. Seguir eligiendo.~n",[R])
	},
	elegir_cartas_mesa(C,P,C2,P2)
	.

evaluar_sumatoria(C,P,C2,P2)-->
	%Caso: es mayor a 15, reinicia y vuelve a elegir de la baraja
	state(J),
	{
		% format("Evaluar 15 puntos~n"),
		member(cartasElegidas(Elegidas),J),
		member(opcionElegida(CartaElegida),J),
		sumatoria([CartaElegida|Elegidas],R),
		R>15,
		format("Cartas suman mas de quince puntos: ~w, reiniciar ~n",[R])
	},
	jugar_jugador(C,P,C2,P2)
	.
evaluar_sumatoria(C,P,C2,P2)-->
	%Caso: las  cartas elegidas suman 15, terminar ronda
	state(J0,J),
	{
		member(cartasElegidas(Elegidas),J0),
		member(opcionElegida(CartaElegida),J0),
		sumatoria([CartaElegida|Elegidas],R),
		R=15,
		P=[Nombre,Baraja,Traidas,_],
		format("Cartas elegidas suman 15 puntos. Termina ronda de jugador ~w~n",[Nombre]),
		select(cartasElegidas(Elegidas),J0,J1),

		%Baraja restante
		member(cartaElegidaBaraja(CartaBaraja),J1),
		subtract(Baraja,[CartaBaraja],Baraja2),
		%Traidas resultante
		append([CartaElegida|Elegidas],Traidas,Traidas2),

		%Cartas Mesa restantes
		select(cartasMesa(CartasMesa),J1,J2),
		subtract(CartasMesa,[CartaElegida],CartasMesa2),
		J=[cartasElegidas([CartaElegida|Elegidas]),cartasMesa(CartasMesa2)|J2],
		%
		C2=CartasMesa2,
		P2=[Nombre,Baraja2,Traidas2,_] %El puntaje se evalua en el siguiente paso

	},
	evaluar_escoba(C,P,C2,P2)
.
evaluar_escoba(_,P,_,P2)-->
	%Hay escoba
	state(J),
	{
		member(cartasMesa(CartasMesa),J),
		length(CartasMesa,L),
		L=0,
		format("escoba!~n"),
		P=[_,_,_,Puntos],
		Puntos2 is Puntos+1,
		P2=[_,_,_,Puntos2]
	}.
evaluar_escoba(_,P,_,P2)-->
	%No hay escoba
	state(J),
	{
		member(cartasMesa(CartasMesa),J),
		length(CartasMesa,L),
		L>0,
		format("Sin escoba~n"),
		P=[_,_,_,Puntos],
		P2=[_,_,_,Puntos]
	}.
%evaluar_opcion_cartas_mesa(C,P,C2,P2)-->
%	state(J),
%	{
%		member(opcionElegida(CartaElegida),J),
%		member(cartasMesa(CartasMesa),J),
%		\+ member(CartaElegida,[a|CartasMesa]),
%		format("Opcion incorrecta, vuelva a intentarlo~n")
%	},
%	elegir_cartas_mesa(C,P,C2,P2).
%evaluar_opcion_cartas_mesa(C,P,C2,P2)-->
%	state(J),
%	{
%		member(opcionElegida(CartaElegida),J),
%		CartaElegida=a,
%		format("abortar seleccion~n")
%	},
%	%Volver al inicio
%	jugar_jugador(C,P,C2,P2).
	

quien_gano(Players,R):-
	%Recibe la lista de jugadores, sin la etiqueta
	puntos_max(Players,0,R). % jugadores, temp, jugador ganador
puntos_max([],_,_).
puntos_max([H|T],Temp,R):-
	%Caso: el jugador no tiene el mayor puntaje
	H=[_,_,_,Escobas],
	Escobas=<Temp,
	%Sigue llamando sin cambios
	puntos_max(T,Temp,R).

puntos_max([H|T],Temp,_):-
	%Caso: El jugador tiene mayor puntaje
	%player(nombre,baraja,cartasTraidas,escobas)
	H=[Nombre,_,_,Escobas],
	%TODO: no contempla empate
	Escobas>Temp,
	Temp2 is Escobas,
	puntos_max(T,Temp2,Nombre).


elegir_baraja(Cartas,Resto):-
	elegir(Elegida,Cartas),
	subtract(Cartas,[Elegida],Resto).

elegir(Elegida2,Opciones):-
	elegir_opcion(Elegida,Opciones,Resultado),
	resultado_opcion(Elegida,Elegida2,Opciones,Resultado).
resultado_opcion(Elegida,Elegida2,_,Resultado):-
	Resultado,
	format("Opcion elegida: ~w~n",[Elegida]),
	Elegida2 = Elegida
	.
resultado_opcion(_,Elegida2,Opciones,Resultado):-
	\+ Resultado,
	format("Opcion incorrecta, vuelva a intentar.~n",[]),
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

esMenorAQuince([],_,true).
esMenorAQuince(Cards,Temp,false):-
	Cards = [Carta|_],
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



member2(Elem,Lista,false):-
	\+ member(Elem,Lista),
	format("No existe carta elegida, intente nuevamente.~n",[])
	.
member2(Elem,Lista,true):-
	member(Elem,Lista).

elegir_opciones(Opciones)--> 
	state(_,S)
	,{
	format("Opciones ~w~n",[Opciones]),
	read(Elegida),
	member(Elegida,Opciones),
	format("Opción elegida: ~w~n",[Elegida]),
	S=[Elegida]
	}.
elegir_opciones(Opciones) --> {format("Opcion incorrecta, intente nuevamente ~n",[])},elegir_opciones(Opciones).

sumatoria(L,R):-
	sumatoriaAux(L,0,R).
sumatoriaAux([H|T],Temp,R):-
	card_score(H,S),
	Temp2 is Temp+S,
	sumatoriaAux(T,Temp2,R).
sumatoriaAux([],Temp,Temp).
