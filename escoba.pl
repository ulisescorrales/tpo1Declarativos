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
	calcular_puntos
	.
reset -->
    state(_, [stock(CardsShuffled),cartasMesa([])]),
    {
        setof(Card, card(Card), Cards),
        random_permutation(Cards, CardsShuffled),
        format("Cartas creadas ~n")
    }.

crear_jugadores(Names) -->
	%Misma forma que en brisca.pl, se agrega el tercer atributo (Traidas) y el cuarto (Puntaje)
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
		length(Baraja,0),%Solo repartir cartas si no hay mas baraja de donde elegir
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
		length(Baraja,L),%Solo repartir cartas si no hay mas baraja
		L>0,
		member(cartasMesa(CartasMesa),S0)
	},
	play_round(Players,CartasMesa)%Como todavía tienen cartas, jugar otra ronda sin repartir
	.
play_rounds -->
	%No hay mas baraja para elegir y las cartas del stock no alcanzan para repartir 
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

calcular_puntos -->
	state(S0,S),
	{
		select(players(Players),S0,S1),
		% format("empezar calcular puntos ~n"),
		sumar_puntos(Players,Players2),
		S=[players(Players2)|S1]
	},
	calculate_winner
	.
% phrase(calcular_puntos,[players([player(marcelo,_,[oros-1,oros-2,2,3,4],0),player(juan,_,[1],0),player(fabian,_,[1,2,3,oros-7],0)])],R).   
calculate_winner -->
	state(S0),
	{
		% format("empezar calculate_winner: ~w~n",[S0]),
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

%Punto por mayor número de cartas
sumar_puntos(Players,Players5):-
	%Sumar punto al que tiene mas cartas obtenidas, sólo si hay uno solo con la maxima cantidad
	%Los puntos de las escobas hechas se sumaron durante la ronda de jugar_jugador
	% format("empezar sumar puntos: ~w~n",[Players]),
	maxima_cantidad_cartas(Players,L1,c),
	maxima_cantidad_cartas(Players,L2,s),
	maxima_cantidad_cartas(Players,L3,o),
	quien_tiene_siete_oro(Players,PlayerOro),
	sumar_punto(Players,L1,Players2),
	sumar_punto(Players2,L2,Players3),
	sumar_punto(Players3,L3,Players4),
	sumar_punto(Players4,PlayerOro,Players5).

sumar_punto(Players,ListaMaximos,Players3):-
	%Si ListaMaximos tiene un solo jugador, se le suma un punto a dicho jugador y se retorna en Players3
	ListaMaximos=[player(Nombre,_,_,_)],
	select(player(Nombre,Baraja,Traidas,Puntos),Players,Players2),
	Puntos2 is Puntos+1,
	Players3=[player(Nombre,Baraja,Traidas,Puntos2)|Players2].

sumar_punto(Players,ListaMaximos,Players):-
	%Si hay mas de un jugador con un maximo en algo, hay empate y no se suma punto, la lista de jugadores queda igual
	length(ListaMaximos,R),
	R>1;
	%Si no hay un jugador con un maximo no se hace nada
	length(ListaMaximos,R),
	R=0.
maxima_cantidad_cartas(Players,L2,Tipo):-
	maxima_cant_aux(Players,0,_,L2,Tipo).

maxima_cant_aux([Player|Resto],TempCant,Max,L2,Tipo):-
	cant_cartas(Player,TempCant2,Tipo),%El Tipo permite contar cantidad de cartas,
	%contar cantidad de oros o de sietes sin tener que repetir el código de este predicado
	%para cada caso:
	%c para cartas,
	%o para contar oros,
	%s para contar sietes
	TempCant2>=TempCant,
	maxima_cant_aux(Resto,TempCant2,Max,L,Tipo),

	verificar_maximo(TempCant2,Max,Player,Player2),
	append(Player2,L,L2). %Si no es el maximo, Player2 es vacío y la lista no se modifica
	
maxima_cant_aux([Player|Resto],Temp,Max,L,Tipo):-
	cant_cartas(Player,Temp2,Tipo),
	Temp2<Temp,
	maxima_cant_aux(Resto,Temp,Max,L,Tipo).
maxima_cant_aux([],Max,Max,[], _).

%Si Temp es maximo, retorna Player si no retorna lista vacía
verificar_maximo(Temp,Max,_,[]):-
	Temp<Max.
verificar_maximo(Temp,Max,Player,[Player]):-
	Temp>=Max.

cant_cartas(Player,ResCantCartas,Tipo):-
	Tipo=c,
	Player=player(_,_,Traidas,_),
	length(Traidas,ResCantCartas).

%Cantidad de oros dada una lista de cartas
cant_cartas(Player,R,Tipo):-
	Tipo=o,%oros
	Player=player(_,_,Traidas,_),
	cant_oros_aux(Traidas,0,R).

%Cantidad de sietes dada una lista de cartas
cant_cartas(Player,R,Tipo):-
	Tipo=s,%sietes
	Player=player(_,_,Traidas,_),
	cant_sietes_aux(Traidas,0,R).
	
cant_oros_aux([Carta|Rest],Temp,R):-
	Carta=oros-_,
	Temp2 is Temp+1,
	cant_oros_aux(Rest,Temp2,R).
cant_oros_aux([Carta|Rest],Temp,R):-
	Carta\=oros-_,
	cant_oros_aux(Rest,Temp,R).
cant_oros_aux([],Res,Res).

cant_sietes_aux([Carta|Rest],Temp,R):-
	Carta=_-7,
	Temp2 is Temp+1,
	cant_sietes_aux(Rest,Temp2,R).
cant_sietes_aux([Carta|Rest],Temp,R):-
	Carta\=_-7,
	cant_sietes_aux(Rest,Temp,R).
cant_sietes_aux([],Res,Res).

quien_tiene_siete_oro([Player|Resto],Res):-
	Player=player(_,_,Traidas,_),
	\+tiene_siete_oro(Traidas),
	quien_tiene_siete_oro(Resto,Res).
quien_tiene_siete_oro([Player|_],[Player]):-
	Player=player(_,_,Traidas,_),
	tiene_siete_oro(Traidas)
	.
quien_tiene_siete_oro([],[]).
tiene_siete_oro([Carta|_]):-
	Carta=oros-7.
tiene_siete_oro([Carta|Resto]):-
	Carta\=oros-7,
	tiene_siete_oro(Resto)
	.
