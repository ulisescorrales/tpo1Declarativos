:- use_module(library(random)).
:- use_module(library(clpfd)).
:- consult('./ronda.pl').

main :-
	phrase(main,[_],[_]).
main --> 
	reset,
	crear_jugadores([marcelo,matias]),
	%dejar 4 cartas en la mesa
	dejar_carta_en_mesa,
	dejar_carta_en_mesa,
	dejar_carta_en_mesa,
	dejar_carta_en_mesa,
	play_rounds,
	calculate_winner
	.
reset -->
    state(_, [stock(Cards),cartasMesa([])]),
    {
	setof(Card, card(Card), Cards),
	format("Cartas creadas ~n")
    }.

crear_jugadores(Names) -->
    state(S0, S),
    {
		same_length(Players, Names),
		%player(nombre,baraja,cartasTraidas,escobas)
		maplist([N,X]>>(X=player(N, [], [],0)), Names, Players),
		S = [players(Players)|S0],
		format("Jugadores creados: ~w~n",[Names])
    }
	.

dejar_carta_en_mesa-->
	state(S0,S),
	{
		select(stock(CartasTotales),S0,S1),
		CartasTotales=[Cima|Resto],
		select(cartasMesa(CartasMesa),S1,S2),
		S=[stock(Resto),cartasMesa([Cima|CartasMesa])|S2]
		% ,format("Cartas en la mesa: ~w~n",[[Cima|CartasMesa]])
	}.
play_rounds -->
	%Verificar que se pueda seguir jugando
	state(S0),
	{
		member(stock(Stock),S0),
		member(players(Players),S0),
		Players=[Player|_],
		Player=player(_,Baraja,_,_),
		length(Baraja,0),%Solo repartir cartas si no hay más baraja de donde elegir
		length(Stock,N1),
		length(Players,N2),
		N1>=N2
	},
	repartir_tres_cartas%Reparte a jugadores
	.
play_rounds -->
	%Verificar que se pueda seguir jugando
	state(S0),
	{
		member(players(Players),S0),
		Players=[Player|_],
		Player=player(_,Baraja,_,_),
		length(Baraja,L),%Solo repartir cartas si no hay más baraja
		L>0,
		member(cartasMesa(CartasMesa),S0)
	},
	play_round(Players,CartasMesa)%Como todavía tienen cartas, jugar otra ronda sin repartir
	.
play_rounds -->
	%No hay más baraja para elegir y las cartas del stock no alcanzan para repartir 
	%%a los jugadores, finalizar
	state(S0),
	{
		member(players(Players),S0),
		Players=[Player|_],
		Player=player(_,Baraja,_,_),
		length(Baraja,0),
		member(stock(Stock),S0),
		length(Stock,N1),
		length(Players,N2),
		N1<N2,
		format("No hay más cartas para repartir, finaliza el juego ~n")
	}
	.
play_round([Player|Resto],CartasMesa)-->
	state(S0,S),
	{
		% format("CartasMesa ronda: ~w~n",[CartasMesa]),
		% format("Player ronda: ~w~n",[Player]),
		Player=player(Nombre,Baraja,Traidas,Puntaje),
		phrase(jugar_jugador(CartasMesa,[Nombre,Baraja,Traidas,Puntaje],CartasMesa2,Player2),[_],_),
		% format("Fin player ~n"),
		% format("C2: ~w~n",[CartasMesa2]),
		% format("P2: ~w~n",[Player2]),
		select(players(Players),S0,S1),
		select(player(Nombre,_,_,_),Players,PlayersOld),
		select(cartasMesa(_),S1,S2),
		Player2=[Nombre2,Baraja2,Traidas2,Puntos2],
		S=[players([player(Nombre2,Baraja2,Traidas2,Puntos2)|PlayersOld]),cartasMesa(CartasMesa2)|S2]
	},
	play_round(Resto,CartasMesa2)
	.
play_round([],_)-->[],{
		format("Evaluando comenzar otra ronda ~n")
	},
	play_rounds
.
repartir_tres_cartas -->
	%Reparte tres cartas a cada jugador
	{
		format("Empezar a repartir tres cartas~n")
	},
	entregar_carta_a_cada_jugador,
	% entregar_carta_a_cada_jugador,
	% entregar_carta_a_cada_jugador,
	state(S),
	{
		% format("S repartiendo cartas: ~w~n",[S]),
		member(players(Players),S),
		member(cartasMesa(CardsTable),S),
		format("Repartidas las Cartas ~n")
	},
	play_round(Players,CardsTable). %Va recorriendo la lista de jugadores
entregar_carta_a_cada_jugador -->
    state(S0, S),
    {
	select(players(Players), S0, S1),
	select(stock(Cards), S1, S2),
	% format("Empezar a repartir a cada jugador ~n"),
	% format("Players entrega: ~w~n",[Players]),
	repartir_cartas(Players, Players1, Cards, Cards1),
	S = [players(Players1), stock(Cards1)|S2] %Players1 poseen cartas, Cards1 es el sobrante
	% ,format("~w~n",[S])
    }.
%Aplica tail recursión
repartir_cartas([], [], Cs, Cs). %Cards1 son las cartas que sobran, o ninguna
repartir_cartas(Ps, Ps, [], []).
repartir_cartas([P|Ps], [P1|Ps1], [C|Cs], Cs1) :-
    P = player(Nombre, A0,Traidas,Puntos), 
    P1 = player(Nombre, [C|A0],Traidas,Puntos), %Agregar una carta al nuevo estado de player
    repartir_cartas(Ps, Ps1, Cs, Cs1). %Seguir repartiendo



diff([], _, []).
diff([H|T], L2, R) :-
    member(H, L2), 
    diff(T, L2, R).
diff([H|T], L2, [H|R]) :-
    \+ member(H, L2), 
    diff(T, L2, R).


%Mazo posee 40 cartas
mazoEntregado([]).
baraja1([]).
baraja2([]).
baraja3([]).

entregarCarta(Carta,Baraja,Entregado,Entregado2,R):-
	card(Carta),
	\+ member(Carta,Entregado),
	append([Carta],Baraja,R),
	append([Carta],Entregado,Entregado2).


%Localizar un el número de elemento
memberNumber(X,Y,N):-
	memberN(X,Y,0,N).
memberN(X,[H|T],Temp,N):-
	X \= H,
	Temp2 is Temp+1,
	memberN(X,T,Temp2,N).




state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

calculate_winner -->
	state(S0),
	{
		member(players(Players),S0),
		ganadores(Players,R),
		format("Ganador: ~w~n",[R])
	}.
	
ganadores(Players,R):-
	%Recibe la lista de jugadores
	%Comienza la llamada desde el segundo jugador
	puntos_max(Players,0,_,R). % jugadores, temp, jugador ganador

puntos_max([],Temp,Temp,[]).%RFinal se iguala en lo que antes era RTemp

puntos_max([Player|T],Temp,Max,RFinal):-
	%Caso: el no tiene el mayor puntaje
	Player=player(_,_,_,Puntos),
	Puntos < Temp ,
	puntos_max(T,Temp,Max,RFinal).%Sigue llamando sin cambios
puntos_max([Player|T],Temp,Max,RFinal2):-
	%Caso: El jugador tiene mayor puntaje
	%player(nombre,baraja,cartasTraidas,escobas)
	Player=player(Nombre,_,_,Puntos),
	%TODO: no contempla empate
	Puntos>=Temp,
	Temp2 is Puntos,
	puntos_max(T,Temp2,Max,RFinal),
	esMax(Nombre,Puntos,Max,Nombre2),
	append(Nombre2,RFinal,RFinal2)
	.
puntos_max([H|T],Temp,Max,RFinal):-
	%Caso: El jugador tiene mayor puntaje
	%player(nombre,baraja,cartasTraidas,escobas)
	H=[_,_,_,Puntos],
	%TODO: no contempla empate
	Puntos>=Temp,
	%sobreescribir
	puntos_max(T,Puntos,Max,RFinal),
	Puntos \= Max
	 .
esMax(_,Puntos,Max,[]):-
	Puntos < Max.
esMax(Nombre,Puntos,Max,[Nombre]):-
	Puntos >= Max.
