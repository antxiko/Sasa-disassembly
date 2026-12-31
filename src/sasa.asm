; ==========================================================================
; Sasa - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l8294h:	equ 0x08294

; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0x8010
;   0x8000..0x8010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8000  AB..............

; ======================================================================
; CODIGO 0x8010..0x8295  (645 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL ARRANQUE =====
; ----------------------------------------------------------------------
inicio:
	di			;8010
	ld sp,0f000h		;8011
	ld hl,0fd9ah		;8014   ; el gancho de la interrupcion
	ld (hl),000h		;8017
	ld de,0fd9bh		;8019   ; el gancho de la interrupcion
	ld bc,00022h		;801c
	ldir		;801f
	ld a,0c3h		;8021   ; un JP al final de los ganchos: los NOP de delante llevan hasta el
	ld (0fdbah),a		;8023   ; el final de los ganchos, donde salta
	ld hl,interrupcion		;8026
	ld (0fdbbh),hl		;8029   ; adonde salta
	ld hl,0e000h		;802c   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	ld (hl),000h		;802f   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	ld de,0e001h		;8031   ; la escena, desde 0; las cuatro se repiten
	ld bc,00400h		;8034
	ldir		;8037
	ld bc,001a2h		;8039   ; pantalla apagada
	call registro_del_video		;803c   ; un registro del chip de video
	ld hl,00000h		;803f
	call para_escribir		;8042   ; direccion de la VRAM, para escribir
	ld a,000h		;8045
borra_la_vram:
	out (098h),a		;8047   ; un byte a la VRAM
	inc hl			;8049
	bit 6,h		;804a   ; los 16 KB
	jr z,borra_la_vram		;804c
	ld hl,00300h		;804e
	ld ix,0b26ch		;8051   ; caracteres repetidos
	ld de,00009h		;8055
	call para_escribir		;8058   ; direccion de la VRAM, para escribir
caracteres_que_se_repiten:		; Hasta un cero: ocho lineas y cuantas veces
	ld c,(ix+008h)		;805b
L_805E:
	push ix		;805e
	ld b,008h		;8060   ; ocho lineas cada vez
	call copia_seguido		;8062   ; copia a la VRAM, desde donde estaba
	pop ix		;8065
	dec c			;8067
	jr nz,L_805E		;8068
	add ix,de		;806a
	ld a,(ix+008h)		;806c
	cp 000h		;806f
	jr nz,caracteres_que_se_repiten		;8071
	ld hl,00008h		;8073
	ld ix,0b356h		;8076   ; caracteres
	ld c,05fh		;807a
	call para_escribir		;807c   ; direccion de la VRAM, para escribir
los_demas_caracteres:
	ld b,008h		;807f
	call copia_seguido		;8081   ; copia a la VRAM, desde donde estaba
	dec c			;8084
	jr nz,los_demas_caracteres		;8085
	ld hl,02300h		;8087   ; en los colores de los caracteres
	ld ix,0b51eh		;808a   ; colores
	call colores		;808e   ; pone colores en la VRAM
	ld hl,02008h		;8091   ; en los colores de los caracteres
	ld ix,0b5f9h		;8094   ; colores letras
	call colores		;8098   ; pone colores en la VRAM
	ld hl,00000h		;809b
	ld de,00800h		;809e   ; a los otros dos tercios de la pantalla
	ld bc,00800h		;80a1
	call copia_en_la_vram		;80a4   ; copia dentro de la VRAM
	ld hl,00800h		;80a7
	ld de,01000h		;80aa
	ld bc,00800h		;80ad
	call copia_en_la_vram		;80b0   ; copia dentro de la VRAM
	ld hl,02000h		;80b3   ; en los colores de los caracteres
	ld de,02800h		;80b6   ; en los colores de los caracteres
	ld bc,00800h		;80b9
	call copia_en_la_vram		;80bc   ; copia dentro de la VRAM
	ld hl,02800h		;80bf   ; en los colores de los caracteres
	ld de,03000h		;80c2   ; en los colores de los caracteres
	ld bc,00800h		;80c5
	call copia_en_la_vram		;80c8   ; copia dentro de la VRAM
portada:
	ld a,007h		;80cb   ; las tres voces
	call calla_voces		;80cd   ; calla las voces que diga A
	call vacia_la_tabla_de_sprites		;80d0   ; vacia los sprites
	ld b,000h		;80d3
	ld ix,0ade5h		;80d5   ; registros del video
registros:
	ld c,(ix+000h)		;80d9
	call registro_del_video		;80dc   ; un registro del chip de video
	inc ix		;80df
	inc b			;80e1
	bit 3,b		;80e2   ; los ocho
	jr z,registros		;80e4
	call valores_del_principio		;80e6   ; los valores del principio
	ld hl,0bf6ch		;80e9   ; sprites comunes
	ld (0e091h),hl		;80ec   ; la lista de sprites
	call carga_sprites		;80ef   ; carga los sprites de la lista
	ld hl,0bf82h		;80f2   ; sprites comunes girados
	ld (0e093h),hl		;80f5   ; la lista de sprites girados
	call carga_sprites_girados		;80f8   ; carga sprites, dados la vuelta
	ld hl,0adedh		;80fb   ; lista portada
	ld (0e08dh),hl		;80fe   ; la lista de lo que hay que dibujar
	ld hl,0aec4h		;8101   ; dibujos portada
	ld (0e08fh),hl		;8104   ; donde estan esos dibujos
	call dibuja_lista		;8107   ; dibuja la lista entera
	ld a,(0e1b7h)		;810a   ; cuantos joysticks: FDh, uno; FBh, dos
	cp 000h		;810d
	jr nz,elige_modo		;810f
	inc a			;8111
	ld (0e1b7h),a		;8112   ; cuantos joysticks: FDh, uno; FBh, dos
	ld a,0aah		;8115   ; la portada
	ld (0e1b1h),a		;8117   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	call musica_del_letrero		;811a   ; la musica del letrero
	jp espera_a_la_interrupcion		;811d
elige_modo:
	ld sp,0f000h		;8120
	ld a,007h		;8123
	call calla_voces		;8125   ; calla las voces que diga A
	ld hl,00500h		;8128
	call espera		;812b   ; una espera
	call pantalla_en_negro		;812e   ; pantalla en negro
	ld hl,0adfdh		;8131   ; lista menu
	ld (0e08dh),hl		;8134   ; la lista de lo que hay que dibujar
	ld hl,0aeceh		;8137   ; dibujos menu
	ld (0e08fh),hl		;813a   ; donde estan esos dibujos
	call dibuja_lista		;813d   ; dibuja la lista entera
	ld bc,00704h		;8140   ; fondo azul
	call registro_del_video		;8143   ; un registro del chip de video
	ld bc,001e2h		;8146
	call registro_del_video		;8149   ; un registro del chip de video
	call menu		;814c
	ld hl,0e000h		;814f   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	ld (hl),032h		;8152   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	cp 004h		;8154   ; de 4 en adelante, dos jugadores
	jp m,que_escena		;8156
	sub 003h		;8159
	ld (hl),082h		;815b
que_escena:		; 1, practica: desde la primera. 2, desde la quinta. 3, desde la novena
	dec a			;815d
	sla a		;815e
	sla a		;8160
	dec a			;8162   ; una menos, porque al empezar se suma
	ld (0e001h),a		;8163   ; la escena, desde 0; las cuatro se repiten
	ld (0e019h),a		;8166   ; la escena guardada del jugador 2
	bit 7,(hl)		;8169
	jr z,a_jugar		;816b
	ld hl,0e1b7h		;816d   ; cuantos joysticks: FDh, uno; FBh, dos
	bit 7,(hl)		;8170   ; ¿ya lo preguntó antes?
	jr nz,a_jugar		;8172
	call pantalla_en_negro		;8174   ; pantalla en negro
	call vacia_la_tabla_de_sprites		;8177   ; vacia los sprites
	ld hl,0ae1ch		;817a   ; lista dos jugadores
	ld (0e08dh),hl		;817d   ; la lista de lo que hay que dibujar
	ld hl,0aedch		;8180   ; dibujos dos jugadores
	ld (0e08fh),hl		;8183   ; donde estan esos dibujos
	call dibuja_lista		;8186   ; dibuja la lista entera
cuantos_joysticks:
	ld c,000h		;8189
	call fila_del_teclado		;818b   ; una fila del teclado
	cp 0fdh		;818e   ; el 1
	jr z,lo_apunta		;8190
	cp 0fbh		;8192   ; el 2
	jr nz,cuantos_joysticks		;8194
lo_apunta:
	ld (0e1b7h),a		;8196   ; cuantos joysticks: FDh, uno; FBh, dos
a_jugar:
	ld a,000h		;8199
	ld (0e1b1h),a		;819b   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	ld bc,00701h		;819e   ; fondo negro
	call registro_del_video		;81a1   ; un registro del chip de video
	ld hl,0ae29h		;81a4   ; lista marcadores
	ld (0e08dh),hl		;81a7   ; la lista de lo que hay que dibujar
	ld hl,0aee4h		;81aa   ; dibujos marcadores
	ld (0e08fh),hl		;81ad   ; donde estan esos dibujos
	call dibuja_lista		;81b0   ; dibuja la lista entera
	call puntos_y_record		;81b3   ; los puntos y el record
	ld sp,0f000h		;81b6
	jp prepara_escena		;81b9
espera_a_la_interrupcion:		; Todo el juego va dentro de ella
	call mando_1		;81bc   ; las luces del teclado o del joystick
	ld a,(0e001h)		;81bf   ; la escena, desde 0; las cuatro se repiten
	and 003h		;81c2
	cp 002h		;81c4
	call z,mando_2		;81c6   ; lo mismo, el otro
	im 1		;81c9
	ld bc,001e2h		;81cb   ; pantalla encendida, y con interrupciones
	call registro_del_video		;81ce   ; un registro del chip de video
	ei			;81d1
da_vueltas:
	jr da_vueltas		;81d2
interrupcion:		; No vuelve por la BIOS: tira lo que habia guardado y hace lo suyo
	in a,(099h)		;81d4   ; el estado del chip de video, y lo pone a cero
	ld (0e15fh),a		;81d6   ; el estado del chip de video
	ld b,00bh		;81d9
tira_la_pila:		; Once parejas de registros
	pop af			;81db
	djnz tira_la_pila		;81dc
	call mira_el_reinicio		;81de
	call mira_la_pausa		;81e1
	ld a,(0e03ah)		;81e4   ; si esta en pausa
	cp 000h		;81e7
	jr nz,sale		;81e9   ; en pausa
	call sprites_a_la_vram		;81eb   ; lleva los sprites a la VRAM
	ld a,(0e1b1h)		;81ee   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	push af			;81f1
	cp 0aah		;81f2
	call z,anima_la_portada		;81f4
	pop af			;81f7
	push af			;81f8
	cp 0bbh		;81f9
	call z,anima_el_letrero		;81fb
	pop af			;81fe
	push af			;81ff
	cp 000h		;8200
	call z,0e095h		;8202   ; la escena: su rutina de cada vuelta
	pop af			;8205
	push af			;8206
	cp 002h		;8207
	call z,muriendo		;8209
	pop af			;820c
	push af			;820d
	cp 003h		;820e
	call z,pasando		;8210
	pop af			;8213
	cp 0aah		;8214
	call nz,puntos_y_record		;8216   ; los puntos y el record
	call toca_voz_a		;8219   ; la voz A
	call toca_voz_b		;821c   ; la voz B
	call toca_voz_c		;821f   ; la voz C
	call apaga_las_notas		;8222   ; y las va apagando
sale:
	ei			;8225
	reti		;8226
mira_la_pausa:
	ld iy,0e038h		;8228   ; la cuenta de la pausa
	call cuenta_atras		;822c   ; una cuenta atras que se recarga sola
	ret nz			;822f
	ld c,007h		;8230
	call fila_del_teclado		;8232   ; una fila del teclado
	cp 0fbh		;8235   ; ESC
	ret nz			;8237
	ld (iy+000h),014h		;8238   ; veinte interrupciones para soltarla
	ld a,(iy+002h)		;823c   ; si esta en pausa
	xor 0ffh		;823f
	ld (iy+002h),a		;8241   ; si esta en pausa
	ret			;8244
mira_el_reinicio:		; CTRL y STOP
	ld c,006h		;8245
	call fila_del_teclado		;8247   ; una fila del teclado
	cp 0fdh		;824a
	ret nz			;824c
	ld c,007h		;824d
	call fila_del_teclado		;824f   ; una fila del teclado
	cp 0efh		;8252
	ret nz			;8254
	ld sp,0f000h		;8255
	jp portada		;8258
anima_la_portada:
	ld a,(0e1b4h)		;825b   ; el reloj de la portada
	dec a			;825e
	ld (0e1b4h),a		;825f   ; el reloj de la portada
	push af			;8262
	and 01fh		;8263   ; cada 32 interrupciones, mira hacia otro lado
	cp 000h		;8265
	call z,gira_en_la_portada		;8267
	pop af			;826a
	and 00fh		;826b   ; y cada 16, dispara
	cp 000h		;826d
	call z,sale_un_disparo		;826f
	call retroceso		;8272   ; el retroceso
	call mueve_balas		;8275   ; mueve las balas
	call sigue_el_disparo		;8278   ; el ruido del disparo
	call ha_acabado_la_musica		;827b   ; ¿ha acabado la musica?
	ret z			;827e
	jp elige_modo		;827f
gira_en_la_portada:
	ld iy,0e1b2h		;8282   ; la cuenta de los giros de la portada
	call cuenta_atras		;8286   ; una cuenta atras que se recarga sola
	ld hl,l8294h		;8289
	ld d,000h		;828c
	ld e,a			;828e
	add hl,de			;828f
	ld a,(hl)			;8290
	call mira_hacia		;8291   ; mira hacia ese lado
L_8294:
	ret			;8294

; ----------------------------------------------------------------------
; DATOS giros_de_la_portada: Hacia donde mira el muñeco en la portada
;   0x8295..0x829b  (6 bytes)
DATA_giros_de_la_portada:
	defb 000h,000h,040h,020h,020h,060h	; 8295

; ======================================================================
; CODIGO 0x829b..0x82b8  (29 bytes)
; ======================================================================


anima_el_letrero:
	call ha_acabado_la_musica		;829b   ; ¿ha acabado la musica?
	ret z			;829e
	jp acaba_el_letrero		;829f
menu:
	ld c,000h		;82a2
	call fila_del_teclado		;82a4   ; una fila del teclado
	ld hl,082b8h		;82a7   ; teclas del menu
	ld b,006h		;82aa
busca_la_tecla:
	cp (hl)			;82ac
	jr z,esa_tecla		;82ad
	inc hl			;82af   ; dos bytes por tecla
	inc hl			;82b0
	djnz busca_la_tecla		;82b1
	jr menu		;82b3
esa_tecla:
	inc hl			;82b5
	ld a,(hl)			;82b6
	ret			;82b7

; ----------------------------------------------------------------------
; DATOS teclas_del_menu: Las teclas del 1 al 6: como se lee cada una y que
;   numero es
;   0x82b8..0x82c4  (12 bytes)
DATA_teclas_del_menu:
	defb 0fdh,001h,0fbh,002h,0f7h,003h,0efh,004h,0dfh,005h,0bfh,006h	; 82b8  ............

; ======================================================================
; CODIGO 0x82c4..0x85cd  (777 bytes)
; ======================================================================


mando_1:
	push af			;82c4
	push bc			;82c5
	ld c,01ch		;82c6
	jr al_registro_7		;82c8
mando_2:
	push af			;82ca
	push bc			;82cb
	ld c,038h		;82cc
al_registro_7:
	ld a,007h		;82ce
	ld b,a			;82d0
	call lee_el_sonido		;82d1   ; lee un registro del sonido
	and 0c0h		;82d4
	or c			;82d6
	ld c,a			;82d7
	call registro_del_sonido		;82d8   ; un registro del sonido
	pop bc			;82db
	pop af			;82dc
	ret			;82dd
azar:		; No sortea nada: lee la lista de 8ECA, un numero cada vez, de atras adelante
	push iy		;82de
	push de			;82e0
	push bc			;82e1
	ld iy,0e03dh		;82e2   ; por donde va la lista del azar
	call cuenta_atras		;82e6   ; una cuenta atras que se recarga sola
	jr nz,el_que_toca		;82e9
	ld b,a			;82eb
	ld a,(0e15ch)		;82ec   ; la cuenta para sacar enemigos
	and 01fh		;82ef
	sub b			;82f1
	neg		;82f2
	ld (iy+000h),a		;82f4   ; por donde va la lista del azar
el_que_toca:
	ld iy,08ecah		;82f7   ; lista del azar
	ld d,000h		;82fb
	ld e,a			;82fd
	add iy,de		;82fe
	ld a,(iy+000h)		;8300
	pop bc			;8303
	pop de			;8304
	pop iy		;8305
	ret			;8307
colores:		; Cuantos y cual, hasta FF
	call para_escribir		;8308   ; direccion de la VRAM, para escribir
un_color:
	ld b,(ix+001h)		;830b
	ld a,(ix+000h)		;830e
	call llena		;8311   ; llena
	inc ix		;8314
	inc ix		;8316
	ld a,(ix+000h)		;8318
	cp 0ffh		;831b
	jr nz,un_color		;831d
	ret			;831f
dibuja:		; HL, el sitio; IX, ancho, alto y caracteres
	push de			;8320
	ld de,01800h		;8321   ; fila 0, columna 0
	add hl,de			;8324
	ld de,00020h		;8325   ; 32 bytes
	ld b,(ix+000h)		;8328
	ld c,(ix+001h)		;832b
	inc ix		;832e
	inc ix		;8330
una_fila:
	push bc			;8332
	call copia		;8333   ; copia a la VRAM
	pop bc			;8336
	add hl,de			;8337   ; la fila siguiente
	dec c			;8338
	jr nz,una_fila		;8339
	pop de			;833b
	ret			;833c
copia_en_la_vram:
	call para_leer		;833d   ; direccion de la VRAM, para leer
	in a,(098h)		;8340   ; un byte de la VRAM
	push hl			;8342
	ld h,d			;8343
	ld l,e			;8344
	call para_escribir		;8345   ; direccion de la VRAM, para escribir
	out (098h),a		;8348   ; un byte a la VRAM
	pop hl			;834a
	inc hl			;834b
	inc de			;834c
	dec bc			;834d
	ld a,b			;834e
	or c			;834f
	jr nz,copia_en_la_vram		;8350
	ret			;8352
dibuja_lista:		; Que dibujo y donde, hasta FF
	ld iy,(0e08dh)		;8353   ; la lista de lo que hay que dibujar
un_dibujo:
	ld ix,(0e08fh)		;8357   ; donde estan esos dibujos
	ld a,(iy+000h)		;835b
	cp 0ffh		;835e
	ret z			;8360
	ld d,000h		;8361
	ld e,(iy+000h)		;8363
	sla e		;8366   ; dos bytes por direccion
	jr nc,su_direccion		;8368
	set 0,d		;836a
su_direccion:
	add ix,de		;836c
	ld e,(ix+000h)		;836e
	ld d,(ix+001h)		;8371
	push de			;8374
	pop ix		;8375
	ld h,(iy+001h)		;8377   ; el sitio en la pantalla
	ld l,(iy+002h)		;837a
	call dibuja		;837d   ; un dibujo en la pantalla
	inc iy		;8380
	inc iy		;8382
	inc iy		;8384
	jr un_dibujo		;8386
carga_sprites:
	ld iy,(0e091h)		;8388   ; la lista de sprites
un_sprite:
	ld ix,0b60ch		;838c   ; sprites guardados
	ld a,(iy+000h)		;8390
	cp 0ffh		;8393
	ret z			;8395
	ld hl,03800h		;8396   ; en los dibujos de los sprites
	ld d,000h		;8399
	ld e,(iy+000h)		;839b
	call por_32		;839e   ; por 32
	add hl,de			;83a1
	ld d,000h		;83a2
	ld e,(iy+001h)		;83a4
	call por_32		;83a7   ; por 32
	add ix,de		;83aa
	ld b,(iy+002h)		;83ac
	call copia		;83af   ; copia a la VRAM
	inc iy		;83b2
	inc iy		;83b4
	inc iy		;83b6
	jr un_sprite		;83b8
carga_sprites_girados:		; Para que miren hacia el otro lado
	ld iy,(0e093h)		;83ba   ; la lista de sprites girados
un_grupo:
	ld ix,0b60ch		;83be   ; sprites guardados
	ld a,(iy+000h)		;83c2
	cp 0ffh		;83c5
	ret z			;83c7
	ld hl,03800h		;83c8   ; en los dibujos de los sprites
	ld d,000h		;83cb
	ld e,(iy+000h)		;83cd
	call por_32		;83d0   ; por 32
	add hl,de			;83d3
	ld d,000h		;83d4
	ld e,(iy+001h)		;83d6
	call por_32		;83d9   ; por 32
	add ix,de		;83dc
	ld b,(iy+002h)		;83de
uno:
	push bc			;83e1
	push hl			;83e2
	push ix		;83e3
	call gira_uno		;83e5   ; lo gira
	pop ix		;83e8
	pop hl			;83ea
	pop bc			;83eb
	ld de,00020h		;83ec   ; un renglon de la pantalla
	add hl,de			;83ef
	add ix,de		;83f0
	djnz uno		;83f2
	inc iy		;83f4
	inc iy		;83f6
	inc iy		;83f8
	jr un_grupo		;83fa
gira_uno:
	ld de,00020h		;83fc   ; un renglon de la pantalla
	add hl,de			;83ff
	ld c,002h		;8400   ; primero la mitad derecha
media:
	ld de,0fff0h		;8402
	add hl,de			;8405
	call para_escribir		;8406   ; direccion de la VRAM, para escribir
	ld b,010h		;8409
una_linea:
	ld a,000h		;840b
	push af			;840d
	ld de,08001h		;840e   ; un bit por cada punta
un_bit:
	ld a,(ix+000h)		;8411
	and d			;8414
	jr z,el_siguiente_bit		;8415   ; ese punto esta vacio
	pop af			;8417
	or e			;8418
	push af			;8419
el_siguiente_bit:
	sla e		;841a
	srl d		;841c
	jr nz,un_bit		;841e
	pop af			;8420
	out (098h),a		;8421   ; un byte a la VRAM
	inc ix		;8423
	djnz una_linea		;8425
	dec c			;8427
	jr nz,media		;8428
	ret			;842a
calla_voces:
	push bc			;842b
	bit 0,a		;842c
	jr z,calla_b		;842e
	ld bc,00800h		;8430
	call registro_del_sonido		;8433   ; un registro del sonido
	ld hl,0e17dh		;8436   ; voz A
	ld (hl),0feh		;8439   ; voz A
calla_b:
	bit 1,a		;843b
	jr z,calla_c		;843d
	ld bc,00900h		;843f
	call registro_del_sonido		;8442   ; un registro del sonido
	ld hl,0e183h		;8445   ; voz B
	ld (hl),0feh		;8448   ; voz B
calla_c:
	bit 2,a		;844a
	jr z,L_8459		;844c
	ld bc,00a00h		;844e
	call registro_del_sonido		;8451   ; un registro del sonido
	ld hl,0e189h		;8454   ; voz C
	ld (hl),0feh		;8457   ; voz C
L_8459:
	pop bc			;8459
	ret			;845a
quita_los_sprites_de_los_demas:
	push hl			;845b
	push bc			;845c
	ld hl,0e0e9h		;845d   ; las dos recargas, o el muelle
	ld b,008h		;8460
L_8462:
	ld (hl),0cfh		;8462   ; las dos recargas, o el muelle
	inc hl			;8464
	djnz L_8462		;8465
	ld hl,0e10dh		;8467   ; las dos bombas
	ld b,038h		;846a
L_846C:
	ld (hl),0cfh		;846c   ; las dos bombas
	inc hl			;846e
	djnz L_846C		;846f
	pop hl			;8471
	pop bc			;8472
	ret			;8473
por_32:
	push bc			;8474
	ld b,005h		;8475
por_dos:
	sla d		;8477
	sla e		;8479
	jr nc,L_847F		;847b
	set 0,d		;847d
L_847F:
	djnz por_dos		;847f
	pop bc			;8481
	ret			;8482
cuenta_atras:		; En IY, lo que falta y con que se recarga. Z, cuando llega a cero
	dec (iy+000h)		;8483
	ld a,(iy+000h)		;8486
	ret nz			;8489
	ld a,(iy+001h)		;848a
	ld (iy+000h),a		;848d   ; y vuelta a empezar
	ret			;8490
espera:
	push bc			;8491
	push af			;8492
espera_larga:
	dec hl			;8493
	ld b,000h		;8494
espera_corta:
	djnz espera_corta		;8496   ; 256 vueltas vacias
	ld a,h			;8498
	or l			;8499
	jr nz,espera_larga		;849a
	pop af			;849c
	pop bc			;849d
	ret			;849e
boton:
	call lee_el_joystick		;849f   ; el joystick
	bit 4,a		;84a2
	ret z			;84a4
	bit 5,a		;84a5
	ret z			;84a7
	ld c,008h		;84a8
	call fila_del_teclado		;84aa   ; una fila del teclado
	bit 0,a		;84ad
	ret			;84af
palanca:		; Devuelve los cuatro bits, a cero el que este apretado: 7, derecha; 0Bh, izquierda; 0Dh, abajo; 0Eh, arriba
	call lee_el_joystick		;84b0   ; primero el joystick
	and 00fh		;84b3
	cp 00fh		;84b5
	ret nz			;84b7
	ld c,008h		;84b8   ; si no, los cursores
	call fila_del_teclado		;84ba   ; una fila del teclado
	and 0f0h		;84bd
	cp 070h		;84bf
	jr z,L_84D0		;84c1
	cp 0b0h		;84c3
	jr z,L_84D3		;84c5
	cp 0d0h		;84c7
	jr z,L_84D6		;84c9
	cp 0e0h		;84cb
	jr z,L_84D9		;84cd
	ret			;84cf
L_84D0:
	ld a,007h		;84d0
	ret			;84d2
L_84D3:
	ld a,00dh		;84d3
	ret			;84d5
L_84D6:
	ld a,00eh		;84d6
	ret			;84d8
L_84D9:
	ld a,00bh		;84d9
	ret			;84db
lee_el_joystick:		; Uno u otro, segun quien juegue y cuantos haya
	ld a,(0e002h)		;84dc   ; que jugador, "1" o "2"
	cp 032h		;84df
	jr z,L_84E7		;84e1
	ld b,000h		;84e3
	jr L_84F2		;84e5
L_84E7:
	ld b,001h		;84e7
	ld hl,0e1b7h		;84e9   ; cuantos joysticks: FDh, uno; FBh, dos
	bit 1,(hl)		;84ec   ; cuantos joysticks: FDh, uno; FBh, dos
	jr nz,L_84F2		;84ee
	ld b,000h		;84f0
L_84F2:
	ld a,00fh		;84f2
	out (0a0h),a		;84f4   ; que registro del sonido
	in a,(0a2h)		;84f6   ; lo lee
	djnz L_8500		;84f8
	and 0dfh		;84fa
	or 04ch		;84fc
	jr L_8504		;84fe
L_8500:
	and 0afh		;8500
	or 003h		;8502
L_8504:
	out (0a1h),a		;8504   ; su valor
	ld a,00eh		;8506
	out (0a0h),a		;8508   ; que registro del sonido
	in a,(0a2h)		;850a   ; lo lee
	ret			;850c
vacia_la_tabla_de_sprites:
	ld hl,01a00h		;850d   ; fila 16, columna 0
	call para_escribir		;8510   ; direccion de la VRAM, para escribir
	ld a,000h		;8513
	ld b,a			;8515
	call llena		;8516   ; llena
	ret			;8519
fila_del_teclado:
	in a,(0aah)		;851a   ; la fila del teclado
	and 0f0h		;851c
	or c			;851e
	out (0aah),a		;851f   ; la elige
	in a,(0a9h)		;8521   ; sus ocho teclas
	ret			;8523
registro_del_video:		; C, el valor; B, cual
	push af			;8524
	ld a,c			;8525
	out (099h),a		;8526   ; registro o direccion del chip de video
	ld a,b			;8528
	set 7,a		;8529
	out (099h),a		;852b   ; registro o direccion del chip de video
	pop af			;852d
	ret			;852e
para_escribir:
	set 6,h		;852f
para_leer:
	push af			;8531
	ld a,l			;8532
	out (099h),a		;8533   ; registro o direccion del chip de video
	ld a,h			;8535
	out (099h),a		;8536   ; registro o direccion del chip de video
	pop af			;8538
	res 6,h		;8539
	ret			;853b
llena:
	out (098h),a		;853c   ; un byte a la VRAM
	nop			;853e
	djnz llena		;853f
	ret			;8541
copia:
	call para_escribir		;8542   ; direccion de la VRAM, para escribir
copia_seguido:
	push af			;8545
un_byte:
	ld a,(ix+000h)		;8546
	out (098h),a		;8549   ; un byte a la VRAM
	inc ix		;854b
	djnz un_byte		;854d
	pop af			;854f
	ret			;8550
registro_del_sonido:		; B, cual; C, el valor
	push af			;8551
	ld a,b			;8552
	cp 007h		;8553
	jr nz,al_chip		;8555
	res 7,c		;8557   ; el 7 lleva tambien los puertos de los joysticks: no los toca
	res 6,c		;8559
	call lee_el_sonido		;855b   ; lee un registro del sonido
	and 0c0h		;855e
	or c			;8560
	ld c,a			;8561
	ld a,007h		;8562
al_chip:
	out (0a0h),a		;8564   ; que registro del sonido
	ld a,c			;8566
	out (0a1h),a		;8567   ; su valor
	pop af			;8569
	ret			;856a
lee_el_sonido:
	out (0a0h),a		;856b   ; que registro del sonido
	in a,(0a2h)		;856d   ; lo lee
	ret			;856f
valores_del_principio:
	ld hl,08afch		;8570   ; valores de la partida
	ld de,0e02ch		;8573   ; la cuenta de los brillos de las barras
	ld bc,00027h		;8576
	ldir		;8579
	ld hl,01c74h		;857b
	call para_escribir		;857e   ; direccion de la VRAM, para escribir
	ld a,0d0h		;8581   ; sin sprites
	out (098h),a		;8583   ; un byte a la VRAM
	ld a,0ffh		;8585
	ld (0e019h),a		;8587   ; la escena guardada del jugador 2
	ld a,005h		;858a   ; cinco vidas
	ld (0e007h),a		;858c   ; sus vidas
	ld (0e01ah),a		;858f   ; sus vidas
	ld hl,085d5h		;8592
	ld de,0e000h		;8595   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	ld bc,00006h		;8598
	ldir		;859b
	ld hl,08b23h		;859d   ; valores de la escena
	ld de,0e053h		;85a0   ; las piezas de la fabrica: linea, columna, dibujo y color
	ld bc,000f2h		;85a3
	ldir		;85a6
	ld hl,085cdh		;85a8   ; valores de la portada
	ld de,0e0e1h		;85ab   ; el jugador: linea
	ld bc,00008h		;85ae
	ldir		;85b1
	ld a,0cfh		;85b3
	ld (0e0e9h),a		;85b5   ; las dos recargas, o el muelle
	ld hl,00601h		;85b8
	ld (0e1b2h),hl		;85bb   ; la cuenta de los giros de la portada
	ld hl,0944eh		;85be
	ld (0e0a4h),hl		;85c1   ; la escena: gastar una bala
	ld a,001h		;85c4
	ld (0e1b4h),a		;85c6   ; el reloj de la portada
	call prepara_el_sonido		;85c9   ; calla y prepara el sonido
	ret			;85cc

; ----------------------------------------------------------------------
; DATOS valores_de_la_portada: Los sprites del muñeco y las marcas del
;   principio
;   0x85cd..0x85db  (14 bytes)
DATA_valores_de_la_portada:
	defb 04ah,058h,000h,00bh,04ah,058h,000h,004h,032h,0ffh,031h,03fh,0e0h,005h	; 85cd  JX..JX..2.1?..

; ======================================================================
; CODIGO 0x85db..0x8910  (821 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== DE UNA ESCENA A OTRA =====
; ----------------------------------------------------------------------
ha_muerto:
	ld a,(0e000h)		;85db   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	and 0f0h		;85de
	or 001h		;85e0
	ld (0e000h),a		;85e2   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	ld sp,0f000h		;85e5
	jp prepara_escena		;85e8
ha_pasado:
	ld a,(0e001h)		;85eb   ; la escena, desde 0; las cuatro se repiten
	and 003h		;85ee
	cp 003h		;85f0
	jr nz,marca_que_ha_pasado		;85f2
	ld a,(0e005h)		;85f4   ; las vidas
	cp 006h		;85f7   ; una vida mas cada cuatro escenas, hasta seis
	jr z,marca_que_ha_pasado		;85f9
	inc a			;85fb
	ld (0e005h),a		;85fc   ; las vidas
marca_que_ha_pasado:
	ld a,(0e000h)		;85ff   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	and 0f0h		;8602
	or 002h		;8604
	ld (0e000h),a		;8606   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	ld sp,0f000h		;8609
prepara_escena:
	ld a,000h		;860c
	ld (0e1b1h),a		;860e   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	ld a,007h		;8611
	call calla_voces		;8613   ; calla las voces que diga A
	call prepara_el_sonido		;8616   ; calla y prepara el sonido
	ld hl,0e000h		;8619   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	bit 0,(hl)		;861c   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	jr z,monta_la_escena		;861e
	ld a,(0e001h)		;8620   ; la escena, desde 0; las cuatro se repiten
	dec a			;8623   ; repite la escena
	ld (0e001h),a		;8624   ; la escena, desde 0; las cuatro se repiten
	ld a,(0e005h)		;8627   ; las vidas
	dec a			;862a   ; con una vida menos
	ld (0e005h),a		;862b   ; las vidas
	call z,fin_de_un_jugador		;862e   ; fin de un jugador
monta_la_escena:
	ld a,(0e000h)		;8631   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	and 0c1h		;8634
	push af			;8636
	cp 041h		;8637
	call z,guarda_la_fabrica		;8639   ; guarda la fabrica
	pop af			;863c
	cp 0c1h		;863d
	call z,cambia_de_jugador		;863f   ; cambia de jugador
	call letrero_de_preparado		;8642   ; el letrero
	call siguiente_escena		;8645   ; la escena siguiente
	call sprites_de_la_escena		;8648   ; los sprites de la escena
	call dibuja_lista		;864b   ; dibuja la lista entera
	call carga_sprites		;864e   ; carga los sprites de la lista
	call carga_sprites_girados		;8651   ; carga sprites, dados la vuelta
	ld a,(0e000h)		;8654   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	and 071h		;8657
	cp 071h		;8659
	call z,recupera_la_fabrica		;865b   ; recupera la fabrica
	call color_del_primer_tesoro		;865e   ; el color del primer tesoro
	ld hl,0e000h		;8661   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	set 6,(hl)		;8664   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	ld a,(0e007h)		;8666   ; sus vidas
	cp 000h		;8669
	jr z,L_8675		;866b
	ld a,(0e01ah)		;866d   ; sus vidas
	cp 000h		;8670
	jp nz,espera_a_la_interrupcion		;8672
L_8675:
	res 7,(hl)		;8675
	jp espera_a_la_interrupcion		;8677
guarda_la_fabrica:		; Lo que se ve de las piezas, y cuales quedan
	ld hl,01820h		;867a   ; fila 1, columna 0
	ld de,01e00h		;867d
	ld bc,00040h		;8680
	call copia_en_la_vram		;8683   ; copia dentro de la VRAM
	ld hl,004d0h		;8686
	ld de,01e40h		;8689
	ld bc,00018h		;868c
	call copia_en_la_vram		;868f   ; copia dentro de la VRAM
	ld a,(0e0cfh)		;8692   ; lo que falta para pasar la escena
	ld (0e008h),a		;8695   ; lo que le faltaba
	ld hl,0e053h		;8698   ; las piezas de la fabrica: linea, columna, dibujo y color
	ld de,0e009h		;869b   ; sus piezas de la fabrica
	ld bc,00010h		;869e
	ldir		;86a1
	ret			;86a3
recupera_la_fabrica:
	ld hl,0e000h		;86a4   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	bit 7,(hl)		;86a7   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	jr z,la_del_1		;86a9
	ld a,(0e002h)		;86ab   ; que jugador, "1" o "2"
	cp 032h		;86ae
	jr z,la_del_2		;86b0
la_del_1:
	ld hl,01e00h		;86b2
	ld de,01820h		;86b5   ; fila 1, columna 0
	ld bc,00040h		;86b8
	call copia_en_la_vram		;86bb   ; copia dentro de la VRAM
	ld hl,01e40h		;86be
	ld de,004d0h		;86c1
	ld bc,00018h		;86c4
	call copia_en_la_vram		;86c7   ; copia dentro de la VRAM
	ld a,(0e008h)		;86ca   ; lo que le faltaba
	ld (0e0cfh),a		;86cd   ; lo que falta para pasar la escena
	ld hl,0e009h		;86d0   ; sus piezas de la fabrica
	ld de,0e053h		;86d3   ; las piezas de la fabrica: linea, columna, dibujo y color
	ld bc,00010h		;86d6
	ldir		;86d9
	ret			;86db
la_del_2:
	ld hl,01f00h		;86dc
	ld de,01820h		;86df   ; fila 1, columna 0
	ld bc,00040h		;86e2
	call copia_en_la_vram		;86e5   ; copia dentro de la VRAM
	ld hl,01f40h		;86e8
	ld de,004d0h		;86eb
	ld bc,00018h		;86ee
	call copia_en_la_vram		;86f1   ; copia dentro de la VRAM
	ld a,(0e01bh)		;86f4   ; lo que le faltaba
	ld (0e0cfh),a		;86f7   ; lo que falta para pasar la escena
	ld hl,0e01ch		;86fa   ; sus piezas de la fabrica
	ld de,0e053h		;86fd   ; las piezas de la fabrica: linea, columna, dibujo y color
	ld bc,00010h		;8700
	ldir		;8703
	ret			;8705
siguiente_escena:
	ld a,(0e001h)		;8706   ; la escena, desde 0; las cuatro se repiten
	inc a			;8709
	ld (0e001h),a		;870a   ; la escena, desde 0; las cuatro se repiten
	call dificultad		;870d   ; la dificultad de esta escena
	ld hl,08b23h		;8710   ; valores de la escena
	ld de,0e053h		;8713   ; las piezas de la fabrica: linea, columna, dibujo y color
	ld bc,0001bh		;8716
	ldir		;8719
	ld hl,00202h		;871b
	ld a,(0e001h)		;871e   ; la escena, desde 0; las cuatro se repiten
	cp 001h		;8721
	jr nz,que_escena_es		;8723
	ld (0e06bh),hl		;8725   ; la cuenta del segundo par de enemigos
que_escena_es:
	ld bc,00054h		;8728
	ld de,0e08dh		;872b   ; la lista de lo que hay que dibujar
	and 003h		;872e
	cp 001h		;8730
	jr z,es_la_fabrica		;8732
	cp 002h		;8734
	jr z,es_el_mar		;8736
	cp 003h		;8738
	jr z,es_la_sala		;873a
	ld hl,08b5dh		;873c   ; escena 1
	ldir		;873f
	ld hl,004d0h		;8741
	call para_escribir		;8744   ; direccion de la VRAM, para escribir
	ld c,003h		;8747
la_puerta:		; Tres caracteres de pared que hay que deshacer a tiros
	ld ix,0b2eah		;8749
	ld b,008h		;874d   ; ocho lineas
	call copia_seguido		;874f   ; copia a la VRAM, desde donde estaba
	dec c			;8752
	jr nz,la_puerta		;8753
	ld a,(0e001h)		;8755   ; la escena, desde 0; las cuatro se repiten
	cp 000h		;8758
	ret nz			;875a
	ld a,002h		;875b
	ld (0e0ceh),a		;875d   ; la cuenta de la caida
	ret			;8760
es_la_fabrica:
	ld hl,08c25h		;8761   ; escena 2
	ldir		;8764
	ret			;8766
es_el_mar:
	ld hl,08cedh		;8767   ; escena 3
	ldir		;876a
	ret			;876c
es_la_sala:
	ld hl,08db5h		;876d   ; escena 4
	ldir		;8770
	ret			;8772
cambia_de_jugador:
	ld hl,0e000h		;8773   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	ld a,(0e002h)		;8776   ; que jugador, "1" o "2"
	cp 032h		;8779
	jr z,le_toca_al_1		;877b
	set 4,(hl)		;877d   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	ld a,(0e001h)		;877f   ; la escena, desde 0; las cuatro se repiten
	ld (0e006h),a		;8782   ; la escena guardada del jugador 1
	ld a,(0e005h)		;8785   ; las vidas
	ld (0e007h),a		;8788   ; sus vidas
	ld a,(0e0cfh)		;878b   ; lo que falta para pasar la escena
	ld (0e008h),a		;878e   ; lo que le faltaba
	ld hl,0e053h		;8791   ; las piezas de la fabrica: linea, columna, dibujo y color
	ld de,0e009h		;8794   ; sus piezas de la fabrica
	ld bc,00010h		;8797
	ldir		;879a
	ld hl,01820h		;879c   ; fila 1, columna 0
	ld de,01e00h		;879f
	ld bc,00040h		;87a2
	call copia_en_la_vram		;87a5   ; copia dentro de la VRAM
	ld hl,004d0h		;87a8
	ld de,01e40h		;87ab
	ld bc,00018h		;87ae
	call copia_en_la_vram		;87b1   ; copia dentro de la VRAM
	ld a,032h		;87b4
	ld (0e002h),a		;87b6   ; que jugador, "1" o "2"
	ld a,(0e019h)		;87b9   ; la escena guardada del jugador 2
	ld (0e001h),a		;87bc   ; la escena, desde 0; las cuatro se repiten
	ld a,(0e01ah)		;87bf   ; sus vidas
	ld (0e005h),a		;87c2   ; las vidas
	ld hl,0e047h		;87c5   ; los puntos del jugador 2
	ld (0e003h),hl		;87c8   ; donde estan sus puntos
	ret			;87cb
le_toca_al_1:
	set 5,(hl)		;87cc
	ld a,(0e001h)		;87ce   ; la escena, desde 0; las cuatro se repiten
	ld (0e019h),a		;87d1   ; la escena guardada del jugador 2
	ld a,(0e005h)		;87d4   ; las vidas
	ld (0e01ah),a		;87d7   ; sus vidas
	ld a,(0e0cfh)		;87da   ; lo que falta para pasar la escena
	ld (0e01bh),a		;87dd   ; lo que le faltaba
	ld hl,0e053h		;87e0   ; las piezas de la fabrica: linea, columna, dibujo y color
	ld de,0e01ch		;87e3   ; sus piezas de la fabrica
	ld bc,00010h		;87e6
	ldir		;87e9
	ld hl,01820h		;87eb   ; fila 1, columna 0
	ld de,01f00h		;87ee
	ld bc,00040h		;87f1
	call copia_en_la_vram		;87f4   ; copia dentro de la VRAM
	ld hl,004d0h		;87f7
	ld de,01f40h		;87fa
	ld bc,00018h		;87fd
	call copia_en_la_vram		;8800   ; copia dentro de la VRAM
	ld a,031h		;8803
	ld (0e002h),a		;8805   ; que jugador, "1" o "2"
	ld a,(0e006h)		;8808   ; la escena guardada del jugador 1
	ld (0e001h),a		;880b   ; la escena, desde 0; las cuatro se repiten
	ld a,(0e007h)		;880e   ; sus vidas
	ld (0e005h),a		;8811   ; las vidas
	ld hl,0e03fh		;8814   ; los puntos del jugador 1, una cifra por byte
	ld (0e003h),hl		;8817   ; donde estan sus puntos
	ret			;881a
sprites_de_la_escena:
	ld hl,08b3eh		;881b   ; valores de cada vida
	ld de,0e06eh		;881e   ; si esta en el suelo
	ld bc,0001fh		;8821
	ldir		;8824
	ld de,0e0e1h		;8826   ; el jugador: linea
	ld bc,00074h		;8829
	ld a,(0e001h)		;882c   ; la escena, desde 0; las cuatro se repiten
	and 003h		;882f
	cp 001h		;8831
	jr z,los_de_la_fabrica		;8833
	cp 002h		;8835
	jr z,los_del_mar		;8837
	cp 003h		;8839
	jr z,los_de_la_sala		;883b
	ld hl,08bb1h		;883d   ; sprites escena 1
	ldir		;8840
	ld hl,01800h		;8842   ; fila 0, columna 0
	ld a,0c1h		;8845   ; el cielo
	call llena_la_pantalla		;8847   ; llena la pantalla
	ret			;884a
los_de_la_fabrica:
	ld hl,08c79h		;884b   ; sprites escena 2
	ldir		;884e
	ld a,(0e001h)		;8850   ; la escena, desde 0; las cuatro se repiten
	cp 001h		;8853
	ret nz			;8855
	ld a,00ch		;8856   ; el primer enemigo, de otro color
	ld (0e118h),a		;8858   ; los cuatro enemigos
	ret			;885b
los_del_mar:
	ld hl,08d41h		;885c   ; sprites escena 3
	ldir		;885f
	ld hl,01880h		;8861   ; fila 4, columna 0
	ld a,0c0h		;8864   ; el agua
	call llena_la_pantalla		;8866   ; llena la pantalla
	ret			;8869
los_de_la_sala:
	ld hl,08e09h		;886a   ; sprites escena 4
	ldir		;886d
	ld hl,00400h		;886f   ; lo que falta para la primera oleada
	ld (0e1a1h),hl		;8872   ; lo que falta para la oleada
	ret			;8875
letrero_de_preparado:
	call pantalla_en_negro		;8876   ; pantalla en negro
	ld hl,01928h		;8879   ; fila 9, columna 8
	ld ix,08910h		;887c   ; texto player ready
	ld b,007h		;8880
	call copia		;8882   ; copia a la VRAM
	ld a,(0e002h)		;8885   ; que jugador, "1" o "2"
	out (098h),a		;8888   ; un byte a la VRAM
	ld b,008h		;888a
	ld ix,08917h		;888c
	call copia_seguido		;8890   ; copia a la VRAM, desde donde estaba
	ld hl,03078h		;8893   ; en los colores de los caracteres
	call para_escribir		;8896   ; direccion de la VRAM, para escribir
	ld a,00fh		;8899
	ld b,030h		;889b
	call llena		;889d   ; llena
	ld de,00018h		;88a0
	ld a,(0e002h)		;88a3   ; que jugador, "1" o "2"
	cp 031h		;88a6
	jr z,parte_del_letrero		;88a8
	add hl,de			;88aa
parte_del_letrero:
	call para_escribir		;88ab   ; direccion de la VRAM, para escribir
	ld a,009h		;88ae
	ld b,018h		;88b0
	call llena		;88b2   ; llena
	ld a,0bbh		;88b5   ; el letrero, con su musica
	ld (0e1b1h),a		;88b7   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	ld hl,00120h		;88ba
	call espera		;88bd   ; una espera
	call musica_del_letrero		;88c0   ; la musica del letrero
	ld (0e1b5h),sp		;88c3   ; para volver aqui cuando acabe
	jp espera_a_la_interrupcion		;88c7
acaba_el_letrero:
	ld sp,(0e1b5h)		;88ca   ; la pila de quien llamo al letrero
	ld a,000h		;88ce
	ld (0e1b1h),a		;88d0   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	ld bc,001a2h		;88d3
	call registro_del_video		;88d6   ; un registro del chip de video
	call pantalla_en_negro		;88d9   ; pantalla en negro
	ld hl,01ab8h		;88dc   ; fila 21, columna 24
	call para_escribir		;88df   ; direccion de la VRAM, para escribir
	ld a,(0e005h)		;88e2   ; las vidas
	dec a			;88e5
	jr z,que_vuelta		;88e6
	ld b,a			;88e8
	ld a,0a5h		;88e9   ; un muñeco por cada vida de repuesto
	call llena		;88eb   ; llena
que_vuelta:
	ld hl,01abdh		;88ee   ; fila 21, columna 29
	call para_escribir		;88f1   ; direccion de la VRAM, para escribir
	ld a,(0e001h)		;88f4   ; la escena, desde 0; las cuatro se repiten
	inc a			;88f7
	srl a		;88f8
	srl a		;88fa
	add a,031h		;88fc
	out (098h),a		;88fe   ; un byte a la VRAM
	ld hl,0ae29h		;8900   ; lista marcadores
	ld (0e08dh),hl		;8903   ; la lista de lo que hay que dibujar
	ld hl,0aee4h		;8906   ; dibujos marcadores
	ld (0e08fh),hl		;8909   ; donde estan esos dibujos
	call dibuja_lista		;890c   ; dibuja la lista entera
	ret			;890f

; ----------------------------------------------------------------------
; DATOS texto_player_ready: "PLAYER" y "READY", con los caracteres del juego
;   0x8910..0x891f  (15 bytes)
DATA_texto_player_ready:
	defb 029h,025h,01fh,02fh,022h,02ah,000h,000h,000h,000h,02ah,022h,01fh,021h,02fh	; 8910  )%./"*....*".!/

; ======================================================================
; CODIGO 0x891f..0x8976  (87 bytes)
; ======================================================================


fin_de_un_jugador:
	call pantalla_en_negro		;891f   ; pantalla en negro
	ld hl,0190ch		;8922   ; fila 8, columna 12
	ld ix,08976h		;8925   ; texto player game over
	ld b,007h		;8929
	call copia		;892b   ; copia a la VRAM
	ld a,(0e002h)		;892e   ; que jugador, "1" o "2"
	out (098h),a		;8931   ; un byte a la VRAM
	ld hl,0196bh		;8933   ; fila 11, columna 11
	ld ix,0897dh		;8936
	ld b,00ah		;893a
	call copia		;893c   ; copia a la VRAM
	ld hl,03078h		;893f   ; en los colores de los caracteres
	call para_escribir		;8942   ; direccion de la VRAM, para escribir
	ld a,00fh		;8945
	ld b,030h		;8947
	call llena		;8949   ; llena
	ld hl,0e000h		;894c   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	bit 7,(hl)		;894f   ; las marcas: bit 0, ha muerto; 1, ha pasado; 2 a 5, los dos jugadores; 6, partida en marcha; 7, juegan dos
	jr nz,sigue_el_otro		;8951
espera_una_tecla:
	ld b,00bh		;8953
	ld c,00ah		;8955
una_fila_de_teclas:
	in a,(0aah)		;8957   ; la fila del teclado
	and 0f0h		;8959
	or c			;895b
	out (0aah),a		;895c   ; la elige
	in a,(0a9h)		;895e   ; sus ocho teclas
	cp 0ffh		;8960
	jr nz,a_la_portada		;8962   ; hay una apretada
	dec c			;8964
	djnz una_fila_de_teclas		;8965
	jr espera_una_tecla		;8967
a_la_portada:
	ld sp,0f000h		;8969
	jp portada		;896c
sigue_el_otro:
	ld hl,01000h		;896f
	call espera		;8972   ; una espera
	ret			;8975

; ----------------------------------------------------------------------
; DATOS texto_player_game_over: "PLAYER" y "GAME OVER"
;   0x8976..0x8987  (17 bytes)
DATA_texto_player_game_over:
	defb 029h,025h,01fh,02fh,022h,02ah,000h,023h,01fh,026h,022h,000h,000h,028h,02dh,022h	; 8976  )%./"*.#.&"..(-"
	defb 02ah	; 8986

; ======================================================================
; CODIGO 0x8987..0x8a3c  (181 bytes)
; ======================================================================


llena_la_pantalla:
	call para_escribir		;8987   ; direccion de la VRAM, para escribir
	ld c,002h		;898a
doscientos_cincuenta_y_seis:
	ld b,000h		;898c
	call llena		;898e   ; llena
	dec c			;8991
	jr nz,doscientos_cincuenta_y_seis		;8992
	ld hl,01a00h		;8994   ; fila 16, columna 0
	call para_escribir		;8997   ; direccion de la VRAM, para escribir
	ld b,080h		;899a
	call llena		;899c   ; llena
	ret			;899f
dificultad:		; De la 16 en adelante, las cuatro ultimas en rueda
	cp 010h		;89a0
	jp m,copia_la_dificultad		;89a2
	and 003h		;89a5
	add a,00ch		;89a7
copia_la_dificultad:
	ld ix,08a3ch		;89a9   ; dificultad de cada escena
	ld d,000h		;89ad
	sla a		;89af
	ld e,a			;89b1
	add ix,de		;89b2
	ld h,(ix+001h)		;89b4
	ld l,(ix+000h)		;89b7
	ld de,0e155h		;89ba   ; la cuenta de los enemigos
	ld bc,0000ah		;89bd
	ldir		;89c0
	ret			;89c2
pantalla_en_negro:
	ld hl,01800h		;89c3   ; fila 0, columna 0
	ld a,000h		;89c6
	call llena_la_pantalla		;89c8   ; llena la pantalla
	ld hl,018c0h		;89cb   ; fila 6, columna 0
	call llena_la_pantalla		;89ce   ; llena la pantalla
	ld a,0d0h		;89d1
	ld (0e0e1h),a		;89d3   ; el jugador: linea
	call sprites_a_la_vram		;89d6   ; lleva los sprites a la VRAM
	ld hl,03f40h		;89d9   ; en los dibujos de los sprites
	call para_escribir		;89dc   ; direccion de la VRAM, para escribir
	ld b,0a0h		;89df
	ld a,000h		;89e1
	call llena		;89e3   ; llena
	ret			;89e6
color_del_primer_tesoro:
	ld a,(0e001h)		;89e7   ; la escena, desde 0; las cuatro se repiten
	and 003h		;89ea
	cp 002h		;89ec
	ret nz			;89ee
	ld hl,08eb9h		;89ef
	ld d,000h		;89f2
	ld a,(0e0cfh)		;89f4   ; lo que falta para pasar la escena
	ld e,a			;89f7
	add hl,de			;89f8
	ld a,(hl)			;89f9
	ld ix,0e145h		;89fa   ; el vehiculo: cuatro sprites
	ld (ix+003h),a		;89fe   ; color
	ld (ix+007h),a		;8a01   ; el otro sprite: color
	ret			;8a04
prepara_el_sonido:
	ld hl,00701h		;8a05
	ld (0e19eh),hl		;8a08   ; la cuenta de la bomba que cae
	ld hl,00401h		;8a0b
	ld (0e1a3h),hl		;8a0e   ; la cuenta del disparo
	ld hl,00501h		;8a11
	ld (0e1a7h),hl		;8a14   ; la cuenta de las burbujas
	ld a,01dh		;8a17
	ld (0e1a6h),a		;8a19   ; el tono del motor de la fabrica
	ld a,0feh		;8a1c   ; callada
	ld (0e17dh),a		;8a1e   ; voz A
	ld (0e183h),a		;8a21   ; voz B
	ld (0e189h),a		;8a24   ; voz C
	ld a,000h		;8a27
	ld (0e198h),a		;8a29   ; lo importante que es el ruido de la voz A
	ld (0e199h),a		;8a2c   ; lo importante que es el de la voz B
	ld (0e19ah),a		;8a2f   ; lo importante que es el de la voz C
	ld (0e19bh),a		;8a32   ; si suena algun motor
	ld (0e1a0h),a		;8a35   ; si suena una bomba
	ld (0e1a5h),a		;8a38   ; si suena un disparo
	ret			;8a3b

; ----------------------------------------------------------------------
; DATOS dificultad_de_cada_escena: Dieciseis direcciones: una por escena,
;   cuatro vueltas
;   0x8a3c..0x8a5c  (32 bytes)
DATA_dificultad_de_cada_escena:
	defb 05ch,08ah,066h,08ah,070h,08ah,07ah,08ah,084h,08ah,08eh,08ah,098h,08ah,0a2h,08ah	; 8a3c  \.f.p.z.........
	defb 0ach,08ah,0b6h,08ah,0c0h,08ah,0cah,08ah,0d4h,08ah,0deh,08ah,0e8h,08ah,0f2h,08ah	; 8a4c  ................

; ----------------------------------------------------------------------
; DATOS dificultades: Diez bytes por escena: cada cuanto se mueven y salen los
;   enemigos, cuantos, y cuantas bombas
;   0x8a5c..0x8afc  (160 bytes)
DATA_dificultades:
	defb 005h,005h,001h,001h,002h,001h,002h,010h,080h,000h,005h,005h,002h,002h,001h,002h	; 8a5c  ................
	defb 002h,030h,030h,000h,003h,003h,001h,001h,001h,002h,002h,010h,0c0h,003h,003h,003h	; 8a6c  .00.............
	defb 002h,002h,001h,004h,004h,010h,080h,003h,004h,004h,001h,001h,002h,002h,002h,010h	; 8a7c  ................
	defb 080h,000h,005h,005h,002h,002h,001h,002h,002h,030h,030h,000h,003h,003h,001h,001h	; 8a8c  .........00.....
	defb 002h,002h,002h,010h,060h,007h,003h,003h,002h,002h,001h,004h,004h,010h,050h,007h	; 8a9c  ....`.........P.
	defb 003h,003h,001h,001h,002h,002h,002h,010h,060h,000h,005h,005h,001h,001h,001h,002h	; 8aac  ........`.......
	defb 002h,030h,030h,000h,003h,003h,001h,001h,002h,002h,002h,010h,040h,007h,003h,003h	; 8abc  .00.........@...
	defb 002h,002h,001h,004h,004h,010h,030h,00fh,002h,002h,001h,001h,002h,002h,002h,010h	; 8acc  ......0.........
	defb 040h,000h,005h,005h,001h,001h,001h,002h,003h,030h,020h,000h,003h,003h,001h,001h	; 8adc  @........0 .....
	defb 002h,002h,002h,010h,040h,00fh,002h,002h,001h,001h,001h,004h,004h,020h,020h,00fh	; 8aec  ....@........  .

; ----------------------------------------------------------------------
; DATOS valores_de_la_partida: Las cuentas del principio y los marcadores a
;   cero
;   0x8afc..0x8b23  (39 bytes)
DATA_valores_de_la_partida:
	defb 003h,003h,001h,008h,003h,008h,001h,008h,003h,003h,014h,014h,001h,001h,000h,010h	; 8afc  ................
	defb 020h,001h,040h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h	; 8b0c   .@0000000000000
	defb 030h,030h,030h,001h,001h,004h,004h	; 8b1c

; ----------------------------------------------------------------------
; DATOS valores_de_la_escena: Las piezas de la fabrica y otras cuentas
;   0x8b23..0x8b3e  (27 bytes)
DATA_valores_de_la_escena:
	defb 008h,010h,000h,000h,008h,020h,000h,000h,008h,0d0h,000h,000h,008h,0e0h,000h,000h	; 8b23  ..... ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h	; 8b33  ...........

; ----------------------------------------------------------------------
; DATOS valores_de_cada_vida: Las cuentas que se ponen a cero en cada intento
;   0x8b3e..0x8b5d  (31 bytes)
DATA_valores_de_cada_vida:
	defb 000h,00ah,00ah,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8b3e  ................
	defb 000h,00ah,00ah,0a3h,000h,000h,018h,006h,006h,00ah,00ah,007h,007h,002h,002h	; 8b4e  ...............

; ----------------------------------------------------------------------
; DATOS escena_1: El helicoptero: que dibujar, adonde saltan sus rutinas y sus
;   margenes
;   0x8b5d..0x8bb1  (84 bytes)
DATA_escena_1:
	defb 036h,0aeh,0ech,0aeh,08ch,0bfh,09fh,0bfh,0c3h,047h,08fh,0c3h,05eh,092h,0c3h,0ceh	; 8b5d  6........G..^...
	defb 091h,0c3h,06dh,09dh,0c3h,0ddh,095h,0c3h,022h,094h,0c3h,067h,095h,0c3h,0c1h,094h	; 8b6d  ..m....."..g....
	defb 0c3h,01ch,094h,0c3h,026h,098h,0c3h,0e9h,096h,006h,0fah,006h,0fah,002h,0feh,003h	; 8b7d  ....&...........
	defb 0fdh,007h,0f9h,008h,0f8h,007h,0f9h,008h,0f8h,00bh,0f6h,00dh,0f3h,025h,003h,00bh	; 8b8d  .............%..
	defb 001h,001h,0ffh,003h,003h,000h,000h,040h,07ch,076h,0fbh,095h,008h,0e0h,08fh,0d8h	; 8b9d  .......@|v......
	defb 010h,00bh,08fh,0c8h	; 8bad

; ----------------------------------------------------------------------
; DATOS sprites_escena_1: Los sprites del principio
;   0x8bb1..0x8c25  (116 bytes)
DATA_sprites_escena_1:
	defb 010h,078h,000h,00bh,010h,078h,004h,001h,077h,020h,0d4h,00fh,0cfh,028h,0d4h,006h	; 8bb1  .x...x..w ...(..
	defb 0cfh,000h,000h,00eh,0cfh,000h,000h,00eh,0cfh,000h,000h,00eh,0cfh,000h,000h,00bh	; 8bc1  ................
	defb 0cfh,000h,000h,00bh,0cfh,000h,000h,00bh,0cfh,000h,000h,001h,0cfh,000h,0c8h,001h	; 8bd1  ................
	defb 0cfh,000h,0cch,001h,0cfh,011h,0a8h,00dh,0cfh,0ffh,0b8h,00dh,0cfh,009h,0b0h,00dh	; 8be1  ................
	defb 0cfh,007h,0b0h,00dh,0cfh,000h,000h,00dh,0cfh,000h,000h,00dh,0cfh,000h,000h,00dh	; 8bf1  ................
	defb 0cfh,000h,000h,00dh,0cfh,000h,0d0h,009h,0cfh,000h,0d0h,009h,0cfh,000h,0d0h,009h	; 8c01  ................
	defb 0cfh,000h,0d0h,009h,087h,050h,088h,00eh,087h,060h,09ch,00eh,097h,050h,090h,001h	; 8c11  .....P...`...P..
	defb 097h,060h,0a4h,001h	; 8c21

; ----------------------------------------------------------------------
; DATOS escena_2: La fabrica
;   0x8c25..0x8c79  (84 bytes)
DATA_escena_2:
	defb 052h,0aeh,0feh,0aeh,0a9h,0bfh,0b9h,0bfh,0c3h,09ch,08fh,0c3h,066h,092h,0c3h,0ceh	; 8c25  R...........f...
	defb 091h,0c3h,07ch,09dh,0c3h,04eh,096h,0c3h,022h,094h,0c3h,090h,095h,0c3h,063h,095h	; 8c35  ..|..N..".....c.
	defb 0c3h,01ch,094h,0c3h,035h,098h,0c3h,03ch,097h,005h,0fbh,006h,0fah,000h,000h,000h	; 8c45  ....5..<........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,009h,0f7h,00bh,0f5h,025h,003h,00bh	; 8c55  .............%..
	defb 001h,001h,004h,00ah,00ah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c65  ................
	defb 000h,00bh,08fh,000h	; 8c75

; ----------------------------------------------------------------------
; DATOS sprites_escena_2: Los sprites del principio
;   0x8c79..0x8ced  (116 bytes)
DATA_sprites_escena_2:
	defb 030h,080h,000h,00bh,030h,080h,004h,004h,0cfh,028h,0d4h,00fh,0cfh,028h,0d4h,006h	; 8c79  0...0....(...(..
	defb 0cfh,000h,000h,007h,0cfh,000h,000h,007h,0cfh,000h,000h,007h,0cfh,000h,000h,00bh	; 8c89  ................
	defb 0cfh,000h,000h,00bh,0cfh,000h,000h,00bh,0cfh,000h,000h,00fh,0cfh,000h,0d0h,001h	; 8c99  ................
	defb 0cfh,000h,0d0h,001h,0cfh,011h,0a8h,005h,0cfh,0ffh,0b8h,003h,0cfh,009h,0b0h,003h	; 8ca9  ................
	defb 0cfh,007h,0b0h,00ch,0cfh,000h,000h,00dh,0cfh,000h,000h,00dh,0cfh,000h,000h,00dh	; 8cb9  ................
	defb 0cfh,000h,000h,00dh,0cfh,000h,0d0h,007h,0cfh,000h,0d0h,007h,0cfh,000h,0d0h,007h	; 8cc9  ................
	defb 0cfh,000h,0d0h,007h,0cfh,020h,088h,00eh,0cfh,030h,09ch,00eh,0cfh,020h,090h,001h	; 8cd9  ..... ...0... ..
	defb 0cfh,030h,0a4h,001h	; 8ce9

; ----------------------------------------------------------------------
; DATOS escena_3: El mar
;   0x8ced..0x8d41  (84 bytes)
DATA_escena_3:
	defb 098h,0aeh,010h,0afh,0bdh,0bfh,0d0h,0bfh,0c3h,0e8h,08fh,0c3h,07eh,092h,0c3h,0d1h	; 8ced  ............~...
	defb 091h,0c3h,07ch,09dh,0c3h,0ddh,095h,0c3h,022h,094h,0c3h,067h,095h,0c3h,063h,095h	; 8cfd  ..|....."..g..c.
	defb 0c3h,01fh,094h,0c3h,05ah,098h,0c3h,080h,097h,005h,0fah,006h,0fah,002h,0feh,002h	; 8d0d  ....Z...........
	defb 0feh,007h,0f9h,007h,0f9h,007h,0f9h,007h,0f9h,00ah,0f4h,00bh,0f5h,02ah,002h,00bh	; 8d1d  .............*..
	defb 002h,002h,005h,00ah,00ah,038h,088h,060h,030h,024h,018h,095h,008h,0e8h,08fh,0e0h	; 8d2d  .....8.`0$......
	defb 010h,00bh,08fh,0d0h	; 8d3d

; ----------------------------------------------------------------------
; DATOS sprites_escena_3: Los sprites del principio
;   0x8d41..0x8db5  (116 bytes)
DATA_sprites_escena_3:
	defb 010h,080h,000h,00fh,010h,080h,004h,001h,027h,028h,0d4h,00fh,0cfh,028h,0d4h,006h	; 8d41  ........'(...(..
	defb 0cfh,000h,000h,001h,0cfh,000h,000h,001h,0cfh,000h,000h,001h,0cfh,000h,000h,001h	; 8d51  ................
	defb 0cfh,000h,000h,001h,0cfh,000h,000h,001h,0cfh,000h,000h,001h,0cfh,000h,0d0h,001h	; 8d61  ................
	defb 0cfh,000h,0d0h,001h,0cfh,011h,0a8h,00fh,0cfh,0ffh,0b8h,00fh,0cfh,009h,0b0h,00fh	; 8d71  ................
	defb 0cfh,007h,0b0h,00fh,0cfh,000h,0b0h,004h,0cfh,000h,0b0h,005h,0cfh,000h,0b0h,004h	; 8d81  ................
	defb 0cfh,000h,0b0h,005h,0cfh,000h,0d0h,00fh,0cfh,000h,0d0h,00fh,0cfh,000h,0d0h,00fh	; 8d91  ................
	defb 0cfh,000h,0d0h,00fh,00bh,020h,088h,00eh,00bh,030h,09ch,00eh,01bh,020h,090h,007h	; 8da1  ..... ...0... ..
	defb 01bh,030h,0a4h,007h	; 8db1

; ----------------------------------------------------------------------
; DATOS escena_4: La sala
;   0x8db5..0x8e09  (84 bytes)
DATA_escena_4:
	defb 09fh,0aeh,014h,0afh,0dah,0bfh,0eah,0bfh,0c3h,03dh,090h,0c3h,085h,092h,0c3h,0ceh	; 8db5  .........=......
	defb 091h,0c3h,07ch,09dh,0c3h,0b2h,096h,0c3h,04eh,094h,0c3h,067h,095h,0c3h,063h,095h	; 8dc5  ..|.....N..g..c.
	defb 0c3h,01ch,094h,0c3h,05ah,098h,0c3h,0b0h,097h,006h,0fah,006h,0fah,002h,0feh,002h	; 8dd5  ....Z...........
	defb 0feh,007h,0f9h,007h,0f9h,007h,0f9h,007h,0f9h,00bh,0f5h,00bh,0f5h,014h,004h,005h	; 8de5  ................
	defb 001h,001h,004h,00ah,00ah,010h,080h,060h,02ah,024h,008h,088h,008h,0e8h,08fh,0e0h	; 8df5  .......`*$......
	defb 010h,023h,08fh,000h	; 8e05

; ----------------------------------------------------------------------
; DATOS sprites_escena_4: Los sprites del principio
;   0x8e09..0x8e7d  (116 bytes)
DATA_sprites_escena_4:
	defb 040h,080h,000h,00fh,040h,080h,004h,004h,0cfh,028h,0d4h,00fh,0cfh,028h,0d4h,006h	; 8e09  @...@....(...(..
	defb 0cfh,000h,000h,005h,0cfh,000h,000h,004h,0cfh,000h,000h,005h,0cfh,000h,000h,009h	; 8e19  ................
	defb 0cfh,000h,000h,008h,0cfh,000h,000h,009h,0cfh,000h,000h,00ch,0cfh,000h,0d0h,001h	; 8e29  ................
	defb 0cfh,000h,0d0h,001h,0cfh,011h,0a8h,00dh,0cfh,0ffh,0a8h,00dh,0cfh,009h,0a8h,00dh	; 8e39  ................
	defb 0cfh,007h,0a8h,00dh,0cfh,000h,000h,00dh,0cfh,000h,000h,00dh,0cfh,000h,000h,00dh	; 8e49  ................
	defb 0cfh,000h,000h,00dh,0cfh,000h,0d0h,007h,0cfh,000h,0d0h,009h,0cfh,000h,0d0h,003h	; 8e59  ................
	defb 0cfh,000h,0d0h,00bh,0cfh,020h,088h,00eh,0cfh,030h,09ch,00eh,0cfh,020h,090h,001h	; 8e69  ..... ...0... ..
	defb 0cfh,030h,0a4h,001h	; 8e79

; ----------------------------------------------------------------------
; DATOS dibujos_del_muelle: Los pasos del muelle y de las recargas
;   0x8e7d..0x8e91  (20 bytes)
DATA_dibujos_del_muelle:
	defb 0fch,0fch,0fch,0fch,0fch,0d8h,0d4h,0fch,0fch,0fch,0fch,0fch,0d4h,0fch,0fch,0d4h	; 8e7d  ................
	defb 0d8h,0d4h,0fch,0d8h	; 8e8d

; ----------------------------------------------------------------------
; DATOS alturas_escena_1: A que altura puede salir un enemigo
;   0x8e91..0x8e9b  (10 bytes)
DATA_alturas_escena_1:
	defb 010h,024h,038h,04ch,060h,010h,024h,038h,04ch,060h	; 8e91  .$8L`.$8L`

; ----------------------------------------------------------------------
; DATOS alturas_escena_3: Lo mismo, en el mar
;   0x8e9b..0x8ea5  (10 bytes)
DATA_alturas_escena_3:
	defb 048h,058h,068h,078h,080h,048h,058h,068h,078h,080h	; 8e9b  HXhx.HXhx.

; ----------------------------------------------------------------------
; DATOS alturas_escena_4: Lo mismo, en la sala
;   0x8ea5..0x8eaf  (10 bytes)
DATA_alturas_escena_4:
	defb 000h,010h,048h,010h,080h,000h,010h,048h,010h,080h	; 8ea5  ..H....H..

; ----------------------------------------------------------------------
; DATOS alturas_de_la_oleada: Lo mismo, las vasijas de la oleada
;   0x8eaf..0x8eb8  (9 bytes)
DATA_alturas_de_la_oleada:
	defb 011h,020h,048h,070h,07fh,07fh,070h,048h,020h	; 8eaf  . Hp..pH 

; ----------------------------------------------------------------------
; DATOS colores_de_los_tesoros: De que color es cada tesoro, segun los que
;   falten
;   0x8eb8..0x8ebe  (6 bytes)
DATA_colores_de_los_tesoros:
	defb 011h,00fh,00bh,00ah,009h,008h	; 8eb8

; ----------------------------------------------------------------------
; DATOS colores_de_la_oleada: De que color es cada oleada
;   0x8ebe..0x8ec2  (4 bytes)
DATA_colores_de_la_oleada:
	defb 006h,003h,007h,00ch	; 8ebe

; ----------------------------------------------------------------------
; DATOS colores_de_los_marcos: Los colores por los que pasan los marcos de la
;   sala
;   0x8ec2..0x8eca  (8 bytes)
DATA_colores_de_los_marcos:
	defb 004h,0abh,09ah,089h,068h,086h,098h,0a9h	; 8ec2  ....h...

; ----------------------------------------------------------------------
; DATOS lista_del_azar: El azar del juego: una lista de numeros de 0 a 10 que
;   se leen en orden
;   0x8eca..0x8f0b  (65 bytes)
DATA_lista_del_azar:
	defb 0bah,005h,005h,007h,003h,008h,000h,003h,003h,009h,009h,006h,009h,006h,004h,007h	; 8eca  ................
	defb 009h,000h,006h,008h,002h,009h,004h,001h,006h,009h,002h,000h,003h,008h,002h,001h	; 8eda  ................
	defb 004h,006h,009h,000h,003h,004h,004h,005h,002h,008h,002h,007h,005h,007h,007h,008h	; 8eea  ................
	defb 008h,003h,000h,008h,005h,001h,007h,003h,008h,000h,007h,007h,009h,002h,008h,009h	; 8efa  ................
	defb 003h	; 8f0a

; ----------------------------------------------------------------------
; DATOS retroceso_normal: Doce pasos: cuanto se mueve y cuanto espera
;   0x8f0b..0x8f23  (24 bytes)
DATA_retroceso_normal:
	defb 003h,001h,003h,001h,002h,001h,002h,002h,002h,002h,001h,002h,001h,003h,001h,003h	; 8f0b  ................
	defb 001h,004h,001h,004h,001h,004h,001h,004h	; 8f1b  ........

; ----------------------------------------------------------------------
; DATOS retroceso_en_la_sala: Lo mismo, donde no hay peso
;   0x8f23..0x8f3b  (24 bytes)
DATA_retroceso_en_la_sala:
	defb 002h,001h,002h,001h,002h,001h,002h,001h,002h,001h,002h,001h,002h,001h,002h,001h	; 8f23  ................
	defb 002h,001h,002h,001h,002h,001h,002h,001h	; 8f33  ........

; ----------------------------------------------------------------------
; DATOS pasos_a_la_derecha: Los dibujos de andar
;   0x8f3b..0x8f41  (6 bytes)
DATA_pasos_a_la_derecha:
	defb 000h,008h,010h,018h,010h,008h	; 8f3b

; ----------------------------------------------------------------------
; DATOS pasos_a_la_izquierda: Los del otro lado
;   0x8f41..0x8f47  (6 bytes)
DATA_pasos_a_la_izquierda:
	defb 020h,028h,030h,038h,030h,028h	; 8f41

; ======================================================================
; CODIGO 0x8f47..0x93a2  (1115 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS CUATRO ESCENAS =====
; ----------------------------------------------------------------------
vuelta_aire:		; Una interrupcion de la primera escena
	call jugador_con_enemigo		;8f47   ; si le toca un enemigo, muere
	call jugador_con_bomba		;8f4a   ; si le toca una bomba, muere
	call jugador_con_vehiculo		;8f4d   ; si le toca el vehiculo de lado, muere
	call balas_con_bombas		;8f50   ; balas contra bombas
	call balas_con_enemigos		;8f53   ; balas contra enemigos
	call enemigos_con_bombas		;8f56   ; enemigos contra bombas
	call mira_si_esta_en_tierra		;8f59   ; mira si esta en tierra
	call bota_en_el_vehiculo		;8f5c   ; bota en el vehiculo
	call saca_enemigos		;8f5f   ; saca enemigos
	call los_helicopteros_disparan		;8f62   ; los helicopteros disparan
	call gira_el_jugador		;8f65   ; gira
	call dispara		;8f68   ; dispara
	call retroceso		;8f6b   ; el retroceso
	call anda		;8f6e   ; anda
	call mueve_balas		;8f71   ; mueve las balas
	call mueve_enemigos		;8f74   ; mueve los enemigos
	call mueve_bombas		;8f77   ; mueve las bombas
	call mueve_el_vehiculo		;8f7a   ; mueve el vehiculo
	call bombas_te_buscan		;8f7d   ; las bombas te buscan
	call peso_en_el_aire		;8f80   ; el peso
	call el_muelle		;8f83   ; el muelle
	call explosiones		;8f86   ; las explosiones
	call brillo_de_las_barras		;8f89   ; los brillos
	call calla_el_helicoptero		;8f8c   ; calla el motor si no queda nadie
	call ruido_del_aire		;8f8f   ; el ruido del aire
	call sigue_el_disparo		;8f92   ; el ruido del disparo
	call motor_del_helicoptero		;8f95   ; el motor del helicoptero
	call misil_que_cae		;8f98   ; el misil que cae
	ret			;8f9b
vuelta_fabrica:		; De la segunda
	call le_da_a_una_pieza		;8f9c   ; balas contra las piezas
	ld a,(0e1b1h)		;8f9f   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	cp 003h		;8fa2
	ret z			;8fa4
	call jugador_con_enemigo		;8fa5   ; si le toca un enemigo, muere
	ld a,(0e1b1h)		;8fa8   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	cp 002h		;8fab
	ret z			;8fad
	call coge_una_recarga		;8fae   ; coge una recarga
	call balas_con_enemigos		;8fb1   ; balas contra enemigos
	call mira_si_pisa		;8fb4   ; mira si pisa
	call aviso_de_la_fabrica		;8fb7   ; el aviso de la puerta
	call saca_enemigos		;8fba   ; saca enemigos
	call gira_el_jugador		;8fbd   ; gira
	call dispara		;8fc0   ; dispara
	call retroceso		;8fc3   ; el retroceso
	call anda		;8fc6   ; anda
	call mueve_balas		;8fc9   ; mueve las balas
	call robots_en_los_huecos		;8fcc   ; robots en los huecos
	call mueve_enemigos		;8fcf   ; mueve los enemigos
	call recargas		;8fd2   ; las recargas
	call peso_en_la_fabrica		;8fd5   ; el peso
	call explosiones		;8fd8   ; las explosiones
	call brillo_de_las_barras		;8fdb   ; los brillos
	call calla_el_helicoptero		;8fde   ; calla el motor si no queda nadie
	call sigue_el_disparo		;8fe1   ; el ruido del disparo
	call motor_de_la_fabrica		;8fe4   ; el motor de la fabrica
	ret			;8fe7
vuelta_mar:		; De la tercera
	call coge_un_tesoro		;8fe8   ; coge un tesoro
	ld a,(0e1b1h)		;8feb   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	cp 003h		;8fee
	ret z			;8ff0
	call jugador_con_enemigo		;8ff1   ; si le toca un enemigo, muere
	call jugador_con_bomba		;8ff4   ; si le toca una bomba, muere
	call jugador_con_vehiculo		;8ff7   ; si le toca el vehiculo de lado, muere
	ld a,(0e1b1h)		;8ffa   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	cp 002h		;8ffd
	ret z			;8fff
	call balas_con_enemigos		;9000   ; balas contra enemigos
	call balas_con_bombas		;9003   ; balas contra bombas
	call bota_en_el_vehiculo		;9006   ; bota en el vehiculo
	call saca_enemigos		;9009   ; saca enemigos
	call los_pulpos_disparan		;900c   ; los pulpos disparan
	call gira_el_jugador		;900f   ; gira
	call dispara		;9012   ; dispara
	call retroceso		;9015   ; el retroceso
	call mueve_balas		;9018   ; mueve las balas
	call mueve_enemigos		;901b   ; mueve los enemigos
	call mueve_burbujas		;901e   ; mueve las burbujas
	call mueve_el_vehiculo		;9021   ; mueve el vehiculo
	call mueve_tesoros		;9024   ; mueve los tesoros
	call flota		;9027   ; flota
	call bota_bajo_el_barco		;902a   ; bota bajo el barco
	call el_muelle		;902d   ; el muelle
	call explosiones		;9030   ; las explosiones
	call brillo_de_las_barras		;9033   ; los brillos
	call burbujas		;9036   ; las burbujas
	call sigue_el_disparo		;9039   ; el ruido del disparo
	ret			;903c
vuelta_sala:		; De la cuarta
	call la_oleada		;903d   ; la oleada
	ld a,(0e1b1h)		;9040   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	cp 003h		;9043
	ret z			;9045
	call jugador_con_enemigo		;9046   ; si le toca un enemigo, muere
	call jugador_con_vasija		;9049   ; si le toca una vasija, muere
	ld a,(0e1b1h)		;904c   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	cp 002h		;904f
	ret z			;9051
	call balas_con_enemigos		;9052   ; balas contra enemigos
	call balas_con_vasijas		;9055   ; balas contra vasijas
	call se_juntan		;9058   ; mira si lo rodean
	call saca_enemigos		;905b   ; saca enemigos
	call saca_vasijas		;905e   ; saca vasijas
	call gira_el_jugador		;9061   ; gira
	call dispara		;9064   ; dispara
	call retroceso		;9067   ; el retroceso
	call inercia		;906a   ; la inercia
	call mueve_balas		;906d   ; mueve las balas
	call aletean_los_de_la_sala		;9070   ; aletean
	call enemigos_te_buscan		;9073   ; te buscan
	call mueve_vasijas		;9076   ; mueve las vasijas
	call colores_de_la_sala		;9079   ; los colores de los marcos
	call explosiones		;907c   ; las explosiones
	call brillo_de_las_barras		;907f   ; los brillos
	call sigue_el_disparo		;9082   ; el ruido del disparo
	call musica_de_la_sala		;9085   ; la musica
	ret			;9088
muriendo:		; Gira sobre si mismo hasta que acaba la musica
	ld a,(0e082h)		;9089   ; hacia donde mira
	add a,004h		;908c
	ld (0e082h),a		;908e   ; hacia donde mira
	and 060h		;9091
	jr z,otro_paso_del_giro		;9093
	xor 060h		;9095
	jr nz,otro_paso_del_giro		;9097
	or 060h		;9099
otro_paso_del_giro:
	ld (0e0e3h),a		;909b   ; el jugador: dibujo
	add a,004h		;909e
	ld (0e0e7h),a		;90a0   ; el jugador, el dibujo del segundo sprite
	call ha_acabado_la_musica		;90a3   ; ¿ha acabado la musica?
	ret z			;90a6
	jp ha_muerto		;90a7
pasando:
	call explosiones		;90aa   ; las explosiones
	call ha_acabado_la_musica		;90ad   ; ¿ha acabado la musica?
	ret z			;90b0
	jp ha_pasado		;90b1
ha_acabado_la_musica:
	ld hl,0e17dh		;90b4   ; voz A
	ld de,00006h		;90b7
	ld b,003h		;90ba
mira_una_voz:
	bit 7,(hl)		;90bc   ; voz A
	ret z			;90be
	add hl,de			;90bf
	djnz mira_una_voz		;90c0
	ret			;90c2
calla_el_helicoptero:
	ld hl,0e115h		;90c3   ; los cuatro enemigos
	ld b,004h		;90c6
mira_si_hay:
	ld a,(hl)			;90c8   ; los cuatro enemigos
	cp 0cfh		;90c9   ; CFh: no esta
	jr nz,hay_alguno		;90cb
	djnz mira_si_hay		;90cd
	call calla_el_motor		;90cf
	ret			;90d2
hay_alguno:
	ld a,b			;90d3
	ld (0e19bh),a		;90d4   ; si suena algun motor
	ret			;90d7

; ----------------------------------------------------------------------
; ===== LOS CHOQUES =====
; ----------------------------------------------------------------------
jugador_con_vasija:
	ld ix,0e0e1h		;90d8   ; el jugador: linea
	ld iy,0e125h		;90dc   ; las vasijas de la oleada, o los tesoros del mar
	ld bc,0f808h		;90e0
	ld de,0f50ah		;90e3
	ld a,004h		;90e6
	call choca_con_alguno		;90e8   ; ¿toca a alguno de estos?
	ret z			;90eb
	ld a,002h		;90ec
	ld (0e1b1h),a		;90ee   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	call musica_de_morir		;90f1   ; la musica de morir
	ret			;90f4
balas_con_vasijas:
	ld ix,0e135h		;90f5   ; las cuatro balas
	ld b,004h		;90f9
una_bala_con_vasijas:
	push bc			;90fb
	ld iy,0e125h		;90fc   ; las vasijas de la oleada, o los tesoros del mar
	ld bc,0fa06h		;9100
	ld de,0fa06h		;9103
	ld a,004h		;9106
	call choca_con_alguno		;9108   ; ¿toca a alguno de estos?
	jr z,la_bala_siguiente		;910b
	ld h,(iy+000h)		;910d   ; linea
	ld l,(iy+001h)		;9110   ; columna
	call explota_pequeno		;9113   ; una explosion de las otras
	ld (ix+000h),0cfh		;9116   ; lo quita
	ld (iy+000h),0cfh		;911a   ; lo quita
	ld a,01eh		;911e   ; 300 puntos
	call suma_puntos		;9120   ; suma puntos, de diez en diez
	call calla_el_disparo		;9123   ; calla el disparo
	call ruido_vasija		;9126   ; el ruido de la vasija
la_bala_siguiente:
	ld de,00004h		;9129   ; cuatro bytes por sprite
	add ix,de		;912c
	pop bc			;912e
	djnz una_bala_con_vasijas		;912f
	ret			;9131
jugador_con_enemigo:
	ld ix,0e0e1h		;9132   ; el jugador: linea
	ld iy,0e115h		;9136   ; los cuatro enemigos
	ld bc,(0e0c6h)		;913a   ; el margen entre jugador y enemigo, de alto
	ld de,(0e0c8h)		;913e   ; y de ancho
	ld a,(0e15ah)		;9142   ; cuantos enemigos
	call choca_con_alguno		;9145   ; ¿toca a alguno de estos?
	ret z			;9148
	ld a,002h		;9149
	ld (0e1b1h),a		;914b   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	call musica_de_morir		;914e   ; la musica de morir
	ret			;9151
jugador_con_vehiculo:
	ld ix,0e0e1h		;9152   ; el jugador: linea
	ld iy,0e145h		;9156   ; el vehiculo: cuatro sprites
	ld bc,0f51ch		;915a
	ld de,0f21ch		;915d
	call se_tocan		;9160   ; ¿se tocan?
	ret z			;9163
	ld a,002h		;9164
	ld (0e1b1h),a		;9166   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	call musica_de_morir		;9169   ; la musica de morir
	ret			;916c
jugador_con_bomba:
	ld ix,0e0e1h		;916d   ; el jugador: linea
	ld iy,0e10dh		;9171   ; las dos bombas
	ld bc,(0e0c2h)		;9175   ; el margen entre jugador y bomba, de alto
	ld de,(0e0c4h)		;9179   ; y de ancho
	ld a,002h		;917d
	call choca_con_alguno		;917f   ; ¿toca a alguno de estos?
	ret z			;9182
	ld a,002h		;9183
	ld (0e1b1h),a		;9185   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	call musica_de_morir		;9188   ; la musica de morir
	ret			;918b
balas_con_bombas:
	ld ix,0e135h		;918c   ; las cuatro balas
	ld b,004h		;9190
una_bala_con_bombas:
	push bc			;9192
	ld iy,0e10dh		;9193   ; las dos bombas
	ld bc,(0e0bah)		;9197   ; el margen entre bala y bomba, de alto
	ld de,(0e0bch)		;919b   ; y de ancho
	ld a,002h		;919f
	call choca_con_alguno		;91a1   ; ¿toca a alguno de estos?
	jr z,la_bala_siguiente_2		;91a4
	ld h,(ix+000h)		;91a6   ; linea
	ld l,(ix+001h)		;91a9   ; columna
	call explota_pequeno		;91ac   ; una explosion de las otras
	ld (ix+000h),0cfh		;91af   ; lo quita
	ld (iy+000h),0cfh		;91b3   ; lo quita
	ld a,005h		;91b7   ; 50 puntos
	call suma_puntos		;91b9   ; suma puntos, de diez en diez
	call calla_el_misil		;91bc   ; calla la bomba
	call calla_el_disparo		;91bf   ; calla el disparo
	call 0e09bh		;91c2   ; la escena: el ruido de darle a una bomba
la_bala_siguiente_2:
	ld de,00004h		;91c5   ; cuatro bytes por sprite
	add ix,de		;91c8
	pop bc			;91ca
	djnz una_bala_con_bombas		;91cb
	ret			;91cd
ruido_al_dar_a_una_bomba:
	jp explosion_aguda		;91ce   ; otro ruido de explosion
ruido_en_el_mar:
	jp ruido_bomba_del_mar		;91d1
enemigos_con_bombas:		; Tambien vale que se den entre ellos
	ld ix,0e115h		;91d4   ; los cuatro enemigos
	ld a,(0e15ah)		;91d8   ; cuantos enemigos
	ld b,a			;91db
un_enemigo_con_bombas:
	push bc			;91dc
	ld iy,0e10dh		;91dd   ; las dos bombas
	ld bc,(0e0beh)		;91e1   ; el margen entre enemigo y bomba, de alto
	ld de,(0e0c0h)		;91e5   ; y de ancho
	ld a,002h		;91e9
	call choca_con_alguno		;91eb   ; ¿toca a alguno de estos?
	jr z,el_enemigo_siguiente		;91ee
	ld h,(ix+000h)		;91f0   ; linea
	ld l,(ix+001h)		;91f3   ; columna
	ld (ix+000h),0cfh		;91f6   ; lo quita
	ld (ix+008h),0cfh		;91fa   ; el segundo sprite: linea
	ld (iy+000h),0cfh		;91fe   ; lo quita
	call explota		;9202   ; una explosion
	ld a,00ah		;9205   ; 100 puntos
	call suma_puntos		;9207   ; suma puntos, de diez en diez
	call calla_el_misil		;920a   ; calla la bomba
	call explosion_grave		;920d   ; ruido de explosion, voz C
el_enemigo_siguiente:
	ld de,00004h		;9210   ; cuatro bytes por sprite
	add ix,de		;9213
	pop bc			;9215
	djnz un_enemigo_con_bombas		;9216
	ret			;9218
balas_con_enemigos:
	ld ix,0e135h		;9219   ; las cuatro balas
	ld b,004h		;921d
una_bala_con_enemigos:
	push bc			;921f
	ld iy,0e115h		;9220   ; los cuatro enemigos
	ld bc,0fa06h		;9224
	ld de,0fa06h		;9227
	ld a,(0e15ah)		;922a   ; cuantos enemigos
	call choca_con_alguno		;922d   ; ¿toca a alguno de estos?
	jr z,la_bala_siguiente_3		;9230
	ld h,(iy+000h)		;9232   ; linea
	ld l,(iy+001h)		;9235   ; columna
	ld (ix+000h),0cfh		;9238   ; lo quita
	ld (iy+000h),0cfh		;923c   ; lo quita
	call explota		;9240   ; una explosion
	ld a,(iy+003h)		;9243   ; color
	cp 005h		;9246   ; los azules no dan puntos
	jr z,lo_propio_de_la_escena		;9248
	ld a,005h		;924a   ; 50 puntos
	call suma_puntos		;924c   ; suma puntos, de diez en diez
	call calla_el_disparo		;924f   ; calla el disparo
lo_propio_de_la_escena:
	call 0e098h		;9252   ; la escena: al darle a un enemigo
la_bala_siguiente_3:
	ld de,00004h		;9255   ; cuatro bytes por sprite
	add ix,de		;9258
	pop bc			;925a
	djnz una_bala_con_enemigos		;925b
	ret			;925d
le_da_al_helicoptero:
	ld (iy+008h),0cfh		;925e   ; el segundo sprite: linea
	call explosion_grave		;9262   ; ruido de explosion, voz C
	ret			;9265
le_da_en_la_fabrica:		; El azul no muere: se queda quieto un rato
	ld a,(iy+003h)		;9266   ; color
	cp 005h		;9269
	jr nz,el_verde_deja_una_recarga		;926b
	ld (iy+000h),h		;926d   ; linea
	ld a,00ah		;9270
	ld (0e157h),a		;9272   ; la segunda cuenta de los enemigos
	jr con_su_ruido		;9275
el_verde_deja_una_recarga:
	call deja_recarga		;9277   ; deja una recarga
con_su_ruido:
	call explosion_grave		;927a   ; ruido de explosion, voz C
	ret			;927d
le_da_al_pulpo:		; Deja un tesoro
	call suelta_un_tesoro		;927e   ; suelta un tesoro
	call ruido_pulpo		;9281   ; el ruido del pulpo
	ret			;9284
le_da_en_la_sala:
	call ruido_enemigo_de_la_sala		;9285   ; el ruido del enemigo
	ret			;9288
coge_un_tesoro:
	ld ix,0e0e1h		;9289   ; el jugador: linea
	ld iy,0e125h		;928d   ; las vasijas de la oleada, o los tesoros del mar
	ld bc,0f503h		;9291
	ld de,0fa06h		;9294
	ld a,004h		;9297
	call choca_con_alguno		;9299   ; ¿toca a alguno de estos?
	ret z			;929c
	ld (iy+000h),0cfh		;929d   ; lo quita
	ld a,050h		;92a1   ; 800 puntos
	call suma_puntos		;92a3   ; suma puntos, de diez en diez
	call ruido_tesoro		;92a6   ; el ruido del tesoro
	ld hl,0e0cfh		;92a9   ; lo que falta para pasar la escena
	push hl			;92ac
	ld a,(hl)			;92ad   ; lo que falta para pasar la escena
	ld d,000h		;92ae
	ld e,a			;92b0
	ld hl,08eb8h		;92b1   ; colores de los tesoros
	add hl,de			;92b4
	ld a,(hl)			;92b5
	ld iy,0e145h		;92b6   ; el vehiculo: cuatro sprites
	ld (iy+003h),a		;92ba   ; color
	ld (iy+007h),a		;92bd   ; el otro sprite: color
	pop hl			;92c0
	dec (hl)			;92c1
	ret nz			;92c2   ; aun faltan
	ld a,003h		;92c3
	ld (0e1b1h),a		;92c5   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	ld a,003h		;92c8
	call calla_voces		;92ca   ; calla las voces que diga A
	call quita_los_sprites_de_los_demas		;92cd   ; quita enemigos y bombas
	ret			;92d0
le_da_a_una_pieza:
	ld ix,0e135h		;92d1   ; las cuatro balas
	ld b,004h		;92d5
una_bala_con_las_piezas:
	push bc			;92d7
	ld iy,0e053h		;92d8   ; las piezas de la fabrica: linea, columna, dibujo y color
	ld bc,0f30dh		;92dc
	ld de,0f30dh		;92df
	ld a,004h		;92e2
	call choca_con_alguno		;92e4   ; ¿toca a alguno de estos?
	jr z,la_bala_siguiente_4		;92e7
	ld a,028h		;92e9
	ld (0e07bh),a		;92eb   ; lo que dura la explosion grande
	ld a,(iy+000h)		;92ee   ; linea
	ld (0e109h),a		;92f1   ; la explosion grande
	ld a,(iy+001h)		;92f4   ; columna
	ld (0e10ah),a		;92f7   ; la explosion grande
	ld (iy+000h),0cfh		;92fa   ; lo quita
	ld (ix+000h),0cfh		;92fe   ; lo quita
	ld a,050h		;9302   ; 800 puntos
	call suma_puntos		;9304   ; suma puntos, de diez en diez
	ld ix,0b197h		;9307
	ld h,000h		;930b
	ld a,(iy+001h)		;930d   ; columna
	srl a		;9310
	srl a		;9312
	srl a		;9314
	add a,020h		;9316
	ld l,a			;9318
	call dibuja		;9319   ; un dibujo en la pantalla
	call calla_el_disparo		;931c   ; calla el disparo
	call explosion_grave		;931f   ; ruido de explosion, voz C
	ld hl,0e0cfh		;9322   ; lo que falta para pasar la escena
	dec (hl)			;9325   ; lo que falta para pasar la escena
	pop bc			;9326
	jr z,fabrica_acabada		;9327
	ret			;9329
la_bala_siguiente_4:
	ld de,00004h		;932a   ; cuatro bytes por sprite
	add ix,de		;932d
	pop bc			;932f
	djnz una_bala_con_las_piezas		;9330
	ret			;9332
fabrica_acabada:
	ld a,003h		;9333
	ld (0e1b1h),a		;9335   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	ld a,003h		;9338
	call calla_voces		;933a   ; calla las voces que diga A
	call quita_los_sprites_de_los_demas		;933d   ; quita enemigos y bombas
	ret			;9340
se_juntan:		; En la sala, si tres enemigos rodean al primero, se dispersan
	ld c,000h		;9341
	ld ix,0e115h		;9343   ; los cuatro enemigos
	ld a,(ix+000h)		;9347   ; linea
	cp 0cfh		;934a   ; CFh: no esta
	ret z			;934c
	ld iy,0e119h		;934d   ; los cuatro enemigos
	ld b,003h		;9351
mira_uno:
	push bc			;9353
	ld a,(iy+000h)		;9354   ; linea
	cp 0cfh		;9357   ; CFh: no esta
	jr z,el_siguiente		;9359
	ld bc,0d030h		;935b
	ld de,0c040h		;935e
	call se_tocan		;9361   ; ¿se tocan?
	jr z,el_siguiente		;9364
	pop bc			;9366
	inc c			;9367
	push bc			;9368
el_siguiente:
	ld de,00004h		;9369   ; cuatro bytes por sprite
	add iy,de		;936c
	pop bc			;936e
	djnz mira_uno		;936f
	ld a,c			;9371
	cp 003h		;9372
	ret nz			;9374
	ld hl,0e07eh		;9375   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	set 7,(hl)		;9378   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	ret			;937a

; ----------------------------------------------------------------------
; ===== EL JUGADOR =====
; ----------------------------------------------------------------------
gira_el_jugador:
	call palanca		;937b   ; la palanca
	ld ix,093a2h		;937e   ; palanca a direccion
	ld b,004h		;9382
busca_la_direccion:
	cp (ix+000h)		;9384
	jr z,esa		;9387
	inc ix		;9389   ; dos bytes por direccion
	inc ix		;938b
	djnz busca_la_direccion		;938d
	ret			;938f
esa:
	ld a,(ix+001h)		;9390
mira_hacia:
	ld hl,0e082h		;9393   ; hacia donde mira
	cp (hl)			;9396   ; hacia donde mira
	ret z			;9397
	ld (hl),a			;9398   ; hacia donde mira
	ld (0e0e3h),a		;9399   ; el jugador: dibujo
	add a,004h		;939c
	ld (0e0e7h),a		;939e   ; el jugador, el dibujo del segundo sprite
	ret			;93a1

; ----------------------------------------------------------------------
; DATOS palanca_a_direccion: Que direccion es cada posicion de la palanca
;   0x93a2..0x93aa  (8 bytes)
DATA_palanca_a_direccion:
	defb 007h,000h,00bh,020h,00dh,040h,00eh,060h	; 93a2  ... .@.`

; ======================================================================
; CODIGO 0x93aa..0xab70  (6086 bytes)
; ======================================================================


dispara:
	ld iy,0e071h		;93aa   ; lo que falta para poder disparar
	call cuenta_atras		;93ae   ; una cuenta atras que se recarga sola
	ret nz			;93b1
	ld a,(0e081h)		;93b2   ; las balas: con que caracter se pintan
	cp 09eh		;93b5   ; no quedan balas
	ret z			;93b7
	call boton		;93b8   ; ¿aprieta el boton?
	ret nz			;93bb
sale_un_disparo:
	call 0e0adh		;93bc   ; la escena: el ruido de disparar
	ld iy,0e135h		;93bf   ; las cuatro balas
	ld ix,0e160h		;93c3   ; hacia donde va cada bala
	ld de,00004h		;93c7   ; cuatro bytes por sprite
	ld b,004h		;93ca
busca_hueco:
	ld a,(iy+000h)		;93cc   ; linea
	cp 0cfh		;93cf   ; CFh: no esta
	jr z,nueva_bala		;93d1
	add iy,de		;93d3
	inc ix		;93d5
	djnz busca_hueco		;93d7
	ret			;93d9
nueva_bala:
	ld a,(0e082h)		;93da   ; hacia donde mira
	ld (0e07dh),a		;93dd   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	ld (ix+000h),a		;93e0   ; hacia donde va cada bala
	push af			;93e3
	ld a,(0e0cah)		;93e4   ; lo que dura una bala
	ld (ix+004h),a		;93e7
	ld a,(0e0cch)		;93ea   ; cada cuanto se puede disparar
	ld (0e071h),a		;93ed   ; lo que falta para poder disparar
	ld a,000h		;93f0   ; y empieza el retroceso
	ld (0e084h),a		;93f2   ; por que paso va el retroceso; 18h, parado
	ld a,001h		;93f5
	ld (0e06dh),a		;93f7   ; lo que falta para el paso siguiente del retroceso
	ld ix,0e0e1h		;93fa   ; el jugador: linea
	ld a,(ix+000h)		;93fe   ; linea
	ld (iy+000h),a		;9401   ; linea
	ld a,(ix+001h)		;9404   ; columna
	ld (iy+001h),a		;9407   ; columna
	pop af			;940a
	srl a		;940b
	srl a		;940d
	add a,068h		;940f
	ld (ix+002h),a		;9411   ; dibujo
	add a,004h		;9414
	ld (ix+006h),a		;9416   ; el otro sprite: dibujo
	jp 0e0a4h		;9419   ; la escena: gastar una bala
disparo_en_el_aire:
	jp ruido_disparo		;941c
disparo_en_el_agua:
	jp ruido_disparo_en_el_agua		;941f
gasta_bala:
	ld iy,0e07fh		;9422   ; las balas: cuantas quedan
	call cuenta_atras		;9426   ; una cuenta atras que se recarga sola
	ld a,(iy+000h)		;9429   ; las balas: cuantas quedan
	ld b,(iy+002h)		;942c   ; las balas: con que caracter se pintan
	jr nz,pinta_las_balas		;942f
	dec (iy+002h)		;9431   ; las balas: con que caracter se pintan
	ld a,(iy+002h)		;9434   ; las balas: con que caracter se pintan
	cp 09fh		;9437
	push bc			;9439
	call z,ruido_ultima_bala		;943a   ; el ruido de la ultima bala
	pop bc			;943d
	ld a,000h		;943e
pinta_las_balas:
	ld hl,01aadh		;9440   ; fila 21, columna 13
	ld d,000h		;9443
	ld e,a			;9445
	add hl,de			;9446
	call para_escribir		;9447   ; direccion de la VRAM, para escribir
	ld a,b			;944a
	out (098h),a		;944b   ; un byte a la VRAM
	ret			;944d
no_gasta:		; En la sala no se acaban
	ret			;944e
mueve_balas:
	ld iy,0e135h		;944f   ; las cuatro balas
	ld ix,0e160h		;9453   ; hacia donde va cada bala
	ld b,004h		;9457
una_bala:
	push bc			;9459
	ld a,(iy+000h)		;945a   ; linea
	cp 0cfh		;945d   ; CFh: no esta
	jr z,la_siguiente_bala		;945f
	call corre_la_bala		;9461   ; una bala
la_siguiente_bala:
	ld de,00004h		;9464   ; cuatro bytes por sprite
	add iy,de		;9467
	inc ix		;9469
	pop bc			;946b
	djnz una_bala		;946c
	ret			;946e
corre_la_bala:
	dec (ix+004h)		;946f
	jr nz,hacia_donde		;9472
	ld (iy+000h),0cfh		;9474   ; lo quita
	ret			;9478
hacia_donde:
	ld a,(0e0cbh)		;9479   ; lo que corre una bala
	ld b,a			;947c
	ld a,(ix+000h)		;947d   ; hacia donde va cada bala
	cp 040h		;9480
	jp m,de_lado		;9482
	cp 040h		;9485
	jr z,baja		;9487
sube:
	call mira_si_topa		;9489   ; la escena: ¿topa la bala?
	jr nz,fuera_la_bala		;948c
	dec (iy+000h)		;948e   ; linea
	djnz sube		;9491
	ret			;9493
baja:
	call mira_si_topa		;9494   ; la escena: ¿topa la bala?
	jr nz,fuera_la_bala		;9497
	inc (iy+000h)		;9499   ; linea
	djnz baja		;949c
	ret			;949e
de_lado:
	cp 000h		;949f
	jr z,hacia_la_derecha		;94a1
hacia_la_izquierda:
	call mira_si_topa		;94a3   ; la escena: ¿topa la bala?
	jr nz,fuera_la_bala		;94a6
	dec (iy+001h)		;94a8   ; columna
	djnz hacia_la_izquierda		;94ab
	ret			;94ad
hacia_la_derecha:
	call mira_si_topa		;94ae   ; la escena: ¿topa la bala?
	jr nz,llega_a_la_pared		;94b1
	inc (iy+001h)		;94b3   ; columna
	djnz hacia_la_derecha		;94b6
	ret			;94b8
llega_a_la_pared:
	call 0e0aah		;94b9   ; la escena: si la bala llega a la pared de la derecha
fuera_la_bala:
	ld (iy+000h),0cfh		;94bc   ; lo quita
	ret			;94c0
golpea_la_puerta:		; Cada bala deshace un punto de la pared, en toda su altura
	ld hl,004c8h		;94c1
	ld de,00008h		;94c4
	ld a,01fh		;94c7
	cp (iy+000h)		;94c9   ; linea
	ret p			;94cc
	ld b,003h		;94cd
que_caracter_es:
	add a,e			;94cf
	add hl,de			;94d0
	cp (iy+000h)		;94d1   ; linea
	jp p,deshace		;94d4
	djnz que_caracter_es		;94d7   ; tres alturas de pared
	ret			;94d9
deshace:
	ld a,00ah		;94da   ; 100 puntos
	call suma_puntos		;94dc   ; suma puntos, de diez en diez
	push hl			;94df
	push iy		;94e0
	ld h,(iy+000h)		;94e2
	ld l,0e4h		;94e5
	call explota		;94e7   ; una explosion
	call explosion_aguda		;94ea   ; otro ruido de explosion
	call calla_el_disparo		;94ed   ; calla el disparo
	pop iy		;94f0
	pop hl			;94f2
	ld a,(iy+000h)		;94f3
	ld b,a			;94f6
	srl b		;94f7
	srl b		;94f9
	srl b		;94fb
	sla b		;94fd
	sla b		;94ff
	sla b		;9501
	sub b			;9503
	srl a		;9504
	sla a		;9506
	ld c,a			;9508
	ld b,000h		;9509
	add hl,bc			;950b
	call para_leer		;950c   ; direccion de la VRAM, para leer
	in a,(098h)		;950f   ; un byte de la VRAM
	ld b,008h		;9511
	ld c,080h		;9513
busca_el_punto:
	push af			;9515
	and c			;9516
	jr nz,borra_el_punto		;9517
	pop af			;9519
	srl c		;951a
	djnz busca_el_punto		;951c
	ld a,003h		;951e   ; no queda pared: por ahi sale
	ld (0e1b1h),a		;9520   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	ld a,003h		;9523
	call calla_voces		;9525   ; calla las voces que diga A
	call quita_los_sprites_de_los_demas		;9528   ; quita enemigos y bombas
	ld a,0c1h		;952b
	ld hl,018bdh		;952d   ; fila 5, columna 29
	call para_escribir		;9530   ; direccion de la VRAM, para escribir
	out (098h),a		;9533   ; un byte a la VRAM
	ld hl,018ddh		;9535   ; fila 6, columna 29
	call para_escribir		;9538   ; direccion de la VRAM, para escribir
	out (098h),a		;953b   ; un byte a la VRAM
	ld hl,018fdh		;953d   ; fila 7, columna 29
	call para_escribir		;9540   ; direccion de la VRAM, para escribir
	out (098h),a		;9543   ; un byte a la VRAM
	ld a,028h		;9545
	ld (0e07bh),a		;9547   ; lo que dura la explosion grande
	ld a,030h		;954a
	ld (0e109h),a		;954c   ; la explosion grande
	ld a,0e0h		;954f
	ld (0e10ah),a		;9551   ; la explosion grande
	ret			;9554
borra_el_punto:
	ld a,c			;9555
	cpl			;9556
	ld c,a			;9557
	pop af			;9558
	and c			;9559
	call para_escribir		;955a   ; direccion de la VRAM, para escribir
	out (098h),a		;955d   ; un byte a la VRAM
	nop			;955f
	out (098h),a		;9560   ; un byte a la VRAM
	ret			;9562
no_hace_nada:
	ret			;9563
mira_si_topa:
	jp 0e0a7h		;9564   ; la escena: si la bala topa
topa_con_el_borde:
	push ix		;9567
	ld ix,0e0d7h		;9569   ; donde se acaba el camino de las balas
	ld a,(iy+000h)		;956d
	cp (ix+000h)		;9570   ; donde se acaba el camino de las balas
	jr z,topa		;9573
	cp (ix+001h)		;9575   ; donde se acaba el camino de las balas
	jr z,topa		;9578
	ld a,(iy+001h)		;957a
	cp (ix+002h)		;957d   ; donde se acaba el camino de las balas
	jr z,topa		;9580
	cp (ix+003h)		;9582   ; donde se acaba el camino de las balas
	jr z,topa		;9585
	pop ix		;9587
	xor a			;9589
	ret			;958a
topa:
	pop ix		;958b
	or 001h		;958d
	ret			;958f
topa_con_una_pared:
	push bc			;9590
	ld bc,00808h		;9591
	call que_hay_ahi		;9594   ; que caracter hay ahi
	pop bc			;9597
	cp 000h		;9598
	ret z			;959a
	ld l,a			;959b
	ld h,000h		;959c
	ld de,0001fh		;959e   ; los primeros caracteres son aire
	and a			;95a1
	sbc hl,de		;95a2
	ret m			;95a4
	xor a			;95a5
	ret			;95a6
retroceso:		; El disparo empuja hacia atras: es la unica manera de moverse por el aire
	ld hl,0e084h		;95a7   ; por que paso va el retroceso; 18h, parado
	ld a,(hl)			;95aa   ; por que paso va el retroceso; 18h, parado
	cp 018h		;95ab   ; ya se ha parado
	ret z			;95ad
	cp 012h		;95ae
	jr nz,un_paso_del_retroceso		;95b0
	ld a,(0e082h)		;95b2   ; hacia donde mira
	ld (0e0e3h),a		;95b5   ; el jugador: dibujo
	add a,004h		;95b8
	ld (0e0e7h),a		;95ba   ; el jugador, el dibujo del segundo sprite
un_paso_del_retroceso:
	ld iy,0e06dh		;95bd   ; lo que falta para el paso siguiente del retroceso
	dec (iy+000h)		;95c1   ; lo que falta para el paso siguiente del retroceso
	ret nz			;95c4
	ld ix,(0e0deh)		;95c5   ; la tabla del retroceso
	ld d,000h		;95c9
	ld a,(hl)			;95cb
	ld e,a			;95cc
	add ix,de		;95cd
	ld a,(ix+001h)		;95cf
	ld (iy+000h),a		;95d2   ; lo que falta para el paso siguiente del retroceso
	inc (hl)			;95d5   ; dos bytes por paso
	inc (hl)			;95d6
	ld b,(ix+000h)		;95d7
	jp 0e0a1h		;95da   ; la escena: el retroceso
empuja_en_el_aire:
	ld iy,0e0e1h		;95dd   ; el jugador: linea
	ld ix,0e0dbh		;95e1   ; hasta donde puede ir el jugador
	ld a,(0e07dh)		;95e5   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	cp 040h		;95e8
	jp m,empuja_de_lado		;95ea
	cp 040h		;95ed
	jr z,empuja_hacia_arriba		;95ef
empuja_hacia_abajo:
	ld a,(iy+000h)		;95f1   ; linea
	cp (ix+000h)		;95f4   ; hasta donde puede ir el jugador
	ret z			;95f7
	inc (iy+000h)		;95f8   ; linea
	inc (iy+004h)		;95fb   ; el otro sprite: linea
	djnz empuja_hacia_abajo		;95fe
	ret			;9600
empuja_hacia_arriba:
	ld a,(iy+000h)		;9601   ; linea
	cp 000h		;9604
	jr nz,sube_uno		;9606
	ld (hl),018h		;9608
	ld a,(0e001h)		;960a   ; la escena, desde 0; las cuatro se repiten
	cp 000h		;960d
	ret z			;960f
	ld a,002h		;9610   ; por arriba del todo se muere, menos en la primera escena
	ld (0e1b1h),a		;9612   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	call musica_de_morir		;9615   ; la musica de morir
	ret			;9618
sube_uno:
	dec (iy+000h)		;9619   ; linea
	dec (iy+004h)		;961c   ; el otro sprite: linea
	djnz empuja_hacia_arriba		;961f
	ret			;9621
empuja_de_lado:
	ld c,a			;9622
	ld a,(0e06eh)		;9623   ; si esta en el suelo
	cp 000h		;9626
	ret nz			;9628
	ld a,c			;9629
	cp 000h		;962a
	jr z,a_la_izquierda		;962c
a_la_derecha:
	ld a,(iy+001h)		;962e   ; columna
	cp (ix+001h)		;9631   ; hasta donde puede ir el jugador
	ret z			;9634
	inc (iy+001h)		;9635   ; columna
	inc (iy+005h)		;9638   ; el otro sprite: columna
	djnz a_la_derecha		;963b
	ret			;963d
a_la_izquierda:
	ld a,(iy+001h)		;963e   ; columna
	cp (ix+002h)		;9641   ; hasta donde puede ir el jugador
	ret z			;9644
	dec (iy+001h)		;9645   ; columna
	dec (iy+005h)		;9648   ; el otro sprite: columna
	djnz a_la_izquierda		;964b
	ret			;964d
empuja_en_la_fabrica:		; Mirando las paredes
	ld iy,0e0e1h		;964e   ; el jugador: linea
	ld a,(0e07dh)		;9652   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	cp 040h		;9655
	jp m,de_lado_2		;9657
	cp 040h		;965a
	jr z,sube_uno_2		;965c
baja_uno:
	call mira_el_suelo		;965e   ; ¿hay suelo?
	ret nz			;9661
	inc (iy+000h)		;9662   ; linea
	inc (iy+004h)		;9665   ; el otro sprite: linea
	djnz baja_uno		;9668
	ret			;966a
sube_uno_2:
	call hay_techo		;966b   ; ¿hay algo encima?
	jr nz,se_para		;966e
	dec (iy+000h)		;9670   ; linea
	dec (iy+004h)		;9673   ; el otro sprite: linea
	djnz sube_uno_2		;9676
	ret			;9678
de_lado_2:
	ld c,a			;9679
	ld a,(0e06eh)		;967a   ; si esta en el suelo
	cp 000h		;967d
	ret nz			;967f
	ld a,c			;9680
	cp 000h		;9681
	jr z,izquierda_2		;9683
derecha_2:
	call mira_a_la_derecha		;9685   ; ¿hay algo a la derecha?
	jr nz,se_para		;9688
	inc (iy+001h)		;968a   ; columna
	inc (iy+005h)		;968d   ; el otro sprite: columna
	djnz derecha_2		;9690
	ret			;9692
izquierda_2:
	call mira_a_la_izquierda_tuya		;9693   ; ¿hay algo a la izquierda?
	jr nz,se_para		;9696
	dec (iy+001h)		;9698   ; columna
	dec (iy+005h)		;969b   ; el otro sprite: columna
	djnz izquierda_2		;969e
	ret			;96a0
se_para:
	ld a,018h		;96a1
	ld (0e084h),a		;96a3   ; por que paso va el retroceso; 18h, parado
	ld a,(0e082h)		;96a6   ; hacia donde mira
	ld (0e0e3h),a		;96a9   ; el jugador: dibujo
	add a,004h		;96ac
	ld (0e0e7h),a		;96ae   ; el jugador, el dibujo del segundo sprite
	ret			;96b1
empuja_en_la_sala:
	jp empuja_y_rebota		;96b2

; ----------------------------------------------------------------------
; ===== LOS ENEMIGOS =====
; ----------------------------------------------------------------------
saca_enemigos:
	ld a,(0e0cfh)		;96b5   ; lo que falta para pasar la escena
	cp 000h		;96b8
	ret z			;96ba
	ld a,(0e07eh)		;96bb   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	and 0c0h		;96be
	ret nz			;96c0
	ld iy,0e15ch		;96c1   ; la cuenta para sacar enemigos
	call cuenta_atras		;96c5   ; una cuenta atras que se recarga sola
	ret nz			;96c8
	ld ix,0e115h		;96c9   ; los cuatro enemigos
	ld iy,0e168h		;96cd   ; como va cada enemigo: bit 0, hacia la izquierda
	ld de,00004h		;96d1   ; cuatro bytes por sprite
	ld a,(0e15ah)		;96d4   ; cuantos enemigos
	ld b,a			;96d7
busca_sitio:
	ld a,(ix+000h)		;96d8   ; linea
	cp 0cfh		;96db   ; CFh: no esta
	jr z,lo_saca		;96dd
	add ix,de		;96df
	inc iy		;96e1
	djnz busca_sitio		;96e3
	ret			;96e5
lo_saca:
	jp 0e0b3h		;96e6   ; la escena: sacar un enemigo
saca_helicoptero:
	ld hl,08e91h		;96e9   ; alturas escena 1
	call altura_al_azar		;96ec   ; una altura al azar
	ld (ix+000h),a		;96ef   ; linea
	ld (ix+008h),a		;96f2   ; el segundo sprite: linea
	set 0,(iy+000h)		;96f5   ; como va cada enemigo: bit 0, hacia la izquierda
	set 0,(iy+002h)		;96f9   ; como va cada enemigo: bit 0, hacia la izquierda
	ld (ix+001h),0ffh		;96fd   ; columna
	ld (ix+002h),0b8h		;9701   ; dibujo
	ld (ix+003h),00ah		;9705   ; color
	ld (ix+009h),007h		;9709   ; el segundo sprite: columna
	ld (ix+00ah),0c0h		;970d   ; el segundo sprite: dibujo
	ld (ix+00bh),08dh		;9711   ; el segundo sprite: color
	call azar		;9715   ; un numero de la lista del azar
	bit 0,a		;9718   ; a cara o cruz, de que lado
	ret z			;971a
	res 0,(iy+000h)		;971b   ; como va cada enemigo: bit 0, hacia la izquierda
	res 0,(iy+002h)		;971f   ; como va cada enemigo: bit 0, hacia la izquierda
	ld (ix+001h),011h		;9723   ; columna
	ld (ix+002h),0a8h		;9727   ; dibujo
	ld (ix+003h),08ah		;972b   ; color
	ld (ix+009h),009h		;972f   ; el segundo sprite: columna
	ld (ix+00ah),0b0h		;9733   ; el segundo sprite: dibujo
	ld (ix+00bh),08dh		;9737   ; el segundo sprite: color
	ret			;973b
saca_en_la_fabrica:
	push iy		;973c
	call ruido_al_salir_enemigo		;973e   ; el ruido al salir
	pop iy		;9741
	ld (ix+000h),008h		;9743   ; por la puerta de arriba
	ld (ix+001h),078h		;9747   ; columna
	call azar		;974b   ; un numero de la lista del azar
	cp 002h		;974e
	jp m,hacia_donde_sale		;9750
	ld a,(0e178h)		;9753   ; el color del aviso de la fabrica
	cp 040h		;9756
	jr z,hacia_donde_sale		;9758
	ld (ix+000h),070h		;975a   ; o por la de abajo
	ld (ix+001h),078h		;975e   ; columna
hacia_donde_sale:
	call azar		;9762   ; un numero de la lista del azar
	sla a		;9765
	sla a		;9767
	or (iy+000h)		;9769
	and 004h		;976c
	ld (iy+000h),a		;976e
	set 7,(iy+000h)		;9771
	ld l,(ix+001h)		;9775   ; columna
	ld a,(0e0e2h)		;9778   ; el jugador: columna
	ld e,a			;977b
	call hacia_ti		;977c   ; hacia que lado sale
	ret			;977f
saca_pulpo:
	ld hl,08e9bh		;9780   ; alturas escena 3
	call altura_al_azar		;9783   ; una altura al azar
	ld (ix+000h),a		;9786
	set 0,(iy+000h)		;9789
	ld (ix+001h),0ffh		;978d
	ld (ix+002h),0b8h		;9791
	ld (ix+003h),00bh		;9795
	call azar		;9799   ; un numero de la lista del azar
	bit 0,a		;979c
	ret z			;979e
	res 0,(iy+000h)		;979f
	ld (ix+001h),009h		;97a3
	ld (ix+002h),0a8h		;97a7
	ld (ix+003h),08ah		;97ab
	ret			;97af
saca_en_la_sala:
	ld hl,08ea5h		;97b0   ; alturas escena 4
	call altura_al_azar		;97b3   ; una altura al azar
	ld (ix+000h),a		;97b6
	ld (ix+001h),080h		;97b9
	cp 000h		;97bd
	ret z			;97bf
	cp 090h		;97c0
	ret z			;97c2
	ld (ix+001h),0efh		;97c3
	ld a,(0e0e2h)		;97c7   ; el jugador: columna
	ld h,000h		;97ca
	ld l,a			;97cc
	ld de,00080h		;97cd
	and a			;97d0
	sbc hl,de		;97d1
	ret p			;97d3
	ld (ix+001h),001h		;97d4
	ret			;97d8
mueve_enemigos:		; De dos en dos, cada pareja a su paso
	ld iy,0e0d0h		;97d9   ; la cuenta del aleteo de los enemigos
	ld ix,0e115h		;97dd   ; los cuatro enemigos
	ld b,004h		;97e1
	call aletea		;97e3   ; cambia de dibujo a los enemigos
	ld iy,0e157h		;97e6   ; la segunda cuenta de los enemigos
	call cuenta_atras		;97ea   ; una cuenta atras que se recarga sola
	jr nz,la_otra_pareja		;97ed
	ld ix,0e115h		;97ef   ; los cuatro enemigos
	ld iy,0e168h		;97f3   ; como va cada enemigo: bit 0, hacia la izquierda
	call una_pareja		;97f7   ; una pareja
la_otra_pareja:
	ld iy,0e06bh		;97fa   ; la cuenta del segundo par de enemigos
	call cuenta_atras		;97fe   ; una cuenta atras que se recarga sola
	ret nz			;9801
	ld ix,0e119h		;9802   ; los cuatro enemigos
	ld iy,0e169h		;9806   ; como va cada enemigo: bit 0, hacia la izquierda
	call una_pareja		;980a   ; una pareja
	ret			;980d
una_pareja:
	ld b,002h		;980e
un_enemigo:
	ld a,(ix+000h)		;9810   ; linea
	cp 0cfh		;9813   ; CFh: no esta
	jr z,el_siguiente_enemigo		;9815
	call 0e0b0h		;9817   ; la escena: mover un enemigo
el_siguiente_enemigo:
	inc iy		;981a
	inc iy		;981c
	ld de,00008h		;981e   ; el segundo de cada pareja
	add ix,de		;9821
	djnz un_enemigo		;9823
	ret			;9825
helicoptero:		; De lado a lado, sin cambiar de altura
	bit 0,(iy+000h)		;9826   ; como va cada enemigo: bit 0, hacia la izquierda
	call z,a_la_derecha_2		;982a   ; hacia la derecha
	bit 0,(iy+000h)		;982d   ; como va cada enemigo: bit 0, hacia la izquierda
	call nz,a_la_izquierda_2		;9831   ; hacia la izquierda
	ret			;9834
robot_de_la_fabrica:
	bit 2,(iy+000h)		;9835   ; como va cada enemigo: bit 0, hacia la izquierda
	call z,robot_baja		;9839   ; baja
	bit 2,(iy+000h)		;983c   ; como va cada enemigo: bit 0, hacia la izquierda
	call nz,robot_sube		;9840   ; sube
	ld a,c			;9843
	cp 000h		;9844
	ret z			;9846
	set 7,(iy+000h)		;9847   ; como va cada enemigo: bit 0, hacia la izquierda
	bit 0,(iy+000h)		;984b   ; como va cada enemigo: bit 0, hacia la izquierda
	call z,robot_a_la_derecha		;984f   ; hacia la derecha
	bit 0,(iy+000h)		;9852   ; como va cada enemigo: bit 0, hacia la izquierda
	call nz,robot_a_la_izquierda		;9856   ; hacia la izquierda
	ret			;9859
sube_y_baja:
	call cambia_de_altura		;985a   ; lo sube o lo baja
	bit 0,(iy+000h)		;985d   ; como va cada enemigo: bit 0, hacia la izquierda
	call z,a_la_derecha_2		;9861   ; hacia la derecha
	bit 0,(iy+000h)		;9864   ; como va cada enemigo: bit 0, hacia la izquierda
	call nz,a_la_izquierda_2		;9868   ; hacia la izquierda
	ret			;986b
a_la_derecha_2:
	ld de,02000h		;986c   ; en los colores de los caracteres
	ld hl,0ff00h		;986f
	call se_pasa_del_borde		;9872   ; mira si pasa del borde
	inc (ix+001h)		;9875   ; columna
	ret			;9878
a_la_izquierda_2:
	ld de,000ffh		;9879
	ld hl,00020h		;987c
	call se_pasa_del_borde		;987f   ; mira si pasa del borde
	dec (ix+001h)		;9882   ; columna
	ret			;9885
robot_a_la_derecha:
	inc (ix+001h)		;9886   ; columna
	push iy		;9889
	push ix		;988b
	pop iy		;988d
	call pared_a_la_derecha		;988f   ; ¿hay pared a la derecha?
	pop iy		;9892
	ret z			;9894   ; no hay pared: sigue
	ld a,(iy+000h)		;9895
	xor 085h		;9898
	ld (iy+000h),a		;989a
	ret			;989d
robot_a_la_izquierda:
	dec (ix+001h)		;989e
	push iy		;98a1
	push ix		;98a3
	pop iy		;98a5
	call pared_a_la_izquierda		;98a7   ; ¿hay pared a la izquierda?
	pop iy		;98aa
	ret z			;98ac   ; no hay pared: sigue
	ld a,(iy+000h)		;98ad
	xor 085h		;98b0
	ld (iy+000h),a		;98b2
	ret			;98b5
robot_baja:
	push iy		;98b6
	push ix		;98b8
	pop iy		;98ba
	call hay_suelo		;98bc   ; ¿hay algo debajo?
	pop iy		;98bf
	jr nz,pisa_suelo		;98c1   ; hay algo debajo
	bit 7,(iy+000h)		;98c3
	jr nz,mira_si_ha_llegado		;98c7
	inc (ix+000h)		;98c9
	ld c,000h		;98cc
	ret			;98ce
pisa_suelo:
	bit 7,(iy+000h)		;98cf
	jr nz,anda_por_el		;98d3
	ld l,(ix+001h)		;98d5
	ld a,(0e0e2h)		;98d8   ; el jugador: columna
	call hacia_ti_casi_siempre		;98db   ; hacia que lado sale
anda_por_el:
	ld c,001h		;98de
	ret			;98e0
mira_si_ha_llegado:
	ld h,000h		;98e1
	ld d,h			;98e3
	ld l,(ix+000h)		;98e4
	ld a,(0e0e1h)		;98e7   ; el jugador: linea
	ld e,a			;98ea
	and a			;98eb
	sbc hl,de		;98ec   ; ¿ha pasado de tu altura?
	jp m,sigue_bajando		;98ee
	ld a,(iy+000h)		;98f1
	xor 001h		;98f4
	or 084h		;98f6
	ld (iy+000h),a		;98f8
	ld c,001h		;98fb
	ret			;98fd
sigue_bajando:
	inc (ix+000h)		;98fe
	res 2,(iy+000h)		;9901
	res 7,(iy+000h)		;9905
	ld c,000h		;9909
	ret			;990b
robot_sube:
	push iy		;990c
	push ix		;990e
	pop iy		;9910
	call hay_techo		;9912   ; ¿hay algo encima?
	pop iy		;9915
	jr nz,topa_arriba		;9917   ; hay algo encima
	bit 7,(iy+000h)		;9919
	jr nz,mira_si_ha_subido		;991d
	dec (ix+000h)		;991f
	ld c,000h		;9922
	ret			;9924
topa_arriba:
	bit 7,(iy+000h)		;9925
	jr nz,anda_por_debajo		;9929
	ld l,(ix+001h)		;992b
	ld a,(0e0e2h)		;992e   ; el jugador: columna
	call hacia_ti_casi_siempre		;9931   ; hacia que lado sale
anda_por_debajo:
	ld c,001h		;9934
	ret			;9936
mira_si_ha_subido:
	ld h,000h		;9937
	ld d,h			;9939
	ld l,(ix+000h)		;993a
	ld a,(0e0e1h)		;993d   ; el jugador: linea
	ld e,a			;9940
	and a			;9941
	sbc hl,de		;9942   ; ¿ha pasado de tu altura?
	jp p,sigue_subiendo		;9944
	ld a,(iy+000h)		;9947
	xor 005h		;994a
	or 080h		;994c
	ld (iy+000h),a		;994e
	ld c,001h		;9951
	ret			;9953
sigue_subiendo:
	dec (ix+000h)		;9954
	set 2,(iy+000h)		;9957
	res 7,(iy+000h)		;995b
	ld c,000h		;995f
	ret			;9961
mueve_el_vehiculo:		; Va siempre a ponerse debajo del jugador
	ld iy,0e087h		;9962   ; la cuenta del vehiculo
	ld ix,0e145h		;9966   ; el vehiculo: cuatro sprites
	ld b,004h		;996a
	call aletea		;996c   ; cambia de dibujo a los enemigos
	ld iy,0e08bh		;996f   ; lo deprisa que va el vehiculo
	call cuenta_atras		;9973   ; una cuenta atras que se recarga sola
	ret nz			;9976
	ld a,(0e0e2h)		;9977   ; el jugador: columna
	sub 008h		;997a
	ld h,000h		;997c
	ld l,a			;997e
	ld ix,0e145h		;997f   ; el vehiculo: cuatro sprites
	ld d,000h		;9983
	ld e,(ix+001h)		;9985   ; columna
	and a			;9988
	sbc hl,de		;9989
	jp m,vehiculo_a_la_izquierda		;998b
	ld a,(ix+001h)		;998e   ; columna
	ld hl,0e0e0h		;9991   ; hasta donde va el vehiculo
	cp (hl)			;9994   ; hasta donde va el vehiculo
	ret z			;9995
	inc (ix+001h)		;9996   ; columna
	inc (ix+005h)		;9999   ; el otro sprite: columna
	inc (ix+009h)		;999c   ; el segundo sprite: columna
	inc (ix+00dh)		;999f   ; el cuarto sprite: columna
	ret			;99a2
vehiculo_a_la_izquierda:
	ld a,(ix+001h)		;99a3   ; columna
	cp 010h		;99a6
	ret z			;99a8
	dec (ix+001h)		;99a9   ; columna
	dec (ix+005h)		;99ac   ; el otro sprite: columna
	dec (ix+009h)		;99af   ; el segundo sprite: columna
	dec (ix+00dh)		;99b2   ; el cuarto sprite: columna
	ret			;99b5
inercia:		; En la sala no hay nada que frene
	ld a,(0e084h)		;99b6   ; por que paso va el retroceso; 18h, parado
	cp 018h		;99b9
	ret m			;99bb
	ld b,002h		;99bc
empuja_y_rebota:
	ld iy,0e0e1h		;99be   ; el jugador: linea
	ld a,(0e07dh)		;99c2   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	cp 040h		;99c5
	jp m,de_lado_3		;99c7
	cp 040h		;99ca
	jr z,sube_2		;99cc
baja_2:
	ld a,(iy+000h)		;99ce   ; linea
	cp 084h		;99d1
	jr z,rebota_abajo		;99d3
	inc (iy+000h)		;99d5   ; linea
	inc (iy+004h)		;99d8   ; el otro sprite: linea
	djnz baja_2		;99db
	ret			;99dd
sube_2:
	ld a,(iy+000h)		;99de   ; linea
	cp 00ch		;99e1
	jr z,rebota_arriba		;99e3
	dec (iy+000h)		;99e5   ; linea
	dec (iy+004h)		;99e8   ; el otro sprite: linea
	djnz sube_2		;99eb
	ret			;99ed
de_lado_3:
	cp 000h		;99ee
	jr z,izquierda_3		;99f0
derecha_3:
	ld a,(iy+001h)		;99f2   ; columna
	cp 0e4h		;99f5
	jr z,rebota_a_la_derecha		;99f7
	inc (iy+001h)		;99f9   ; columna
	inc (iy+005h)		;99fc   ; el otro sprite: columna
	djnz derecha_3		;99ff
	ret			;9a01
izquierda_3:
	ld a,(iy+001h)		;9a02   ; columna
	cp 00ch		;9a05
	jr z,rebota_a_la_izquierda		;9a07
	dec (iy+001h)		;9a09   ; columna
	dec (iy+005h)		;9a0c   ; el otro sprite: columna
	djnz izquierda_3		;9a0f
	ret			;9a11
rebota_abajo:
	ld a,040h		;9a12
	jr otra_direccion		;9a14
rebota_arriba:
	ld a,060h		;9a16
	jr otra_direccion		;9a18
rebota_a_la_derecha:
	ld a,000h		;9a1a
	jr otra_direccion		;9a1c
rebota_a_la_izquierda:
	ld a,020h		;9a1e
otra_direccion:
	ld (0e07dh),a		;9a20   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	ret			;9a23
mira_el_suelo:
	push bc			;9a24
	ld bc,01004h		;9a25
	call que_hay_ahi		;9a28   ; que caracter hay ahi
	cp 000h		;9a2b
	jr z,cae		;9a2d
	in a,(098h)		;9a2f   ; un byte de la VRAM
	cp 000h		;9a31
	jr z,cae		;9a33
	ld (0e06eh),a		;9a35   ; si esta en el suelo
	pop bc			;9a38
	ret			;9a39
cae:
	ld a,(0e06eh)		;9a3a   ; si esta en el suelo
	cp 000h		;9a3d
	jr z,fin_del_suelo		;9a3f
	ld a,000h		;9a41
	ld (0e06eh),a		;9a43   ; si esta en el suelo
	ld (0e084h),a		;9a46   ; por que paso va el retroceso; 18h, parado
	ld b,002h		;9a49
se_separa_del_suelo:
	dec (iy+000h)		;9a4b
	dec (iy+004h)		;9a4e
	djnz se_separa_del_suelo		;9a51
	ld a,00ah		;9a53
	ld (0e07ch),a		;9a55   ; una espera al caer
fin_del_suelo:
	pop bc			;9a58
	ret			;9a59
suma_puntos:		; A, cuantos dieces
	push bc			;9a5a
	push hl			;9a5b
	ld b,a			;9a5c
uno_mas:
	ld hl,(0e003h)		;9a5d   ; donde estan sus puntos
una_cifra:
	inc (hl)			;9a60
	ld a,(hl)			;9a61
	cp 03ah		;9a62   ; pasa de nueve: me llevo una
	jr nz,hasta_acabar		;9a64
	ld (hl),030h		;9a66   ; el cero, en letra
	inc hl			;9a68
	jr una_cifra		;9a69
hasta_acabar:
	djnz uno_mas		;9a6b
	pop hl			;9a6d
	pop bc			;9a6e
	ret			;9a6f
aletea:
	call cuenta_atras		;9a70   ; una cuenta atras que se recarga sola
	ret nz			;9a73
	ld de,00004h		;9a74   ; cuatro bytes por sprite
cambia_un_dibujo:
	bit 2,(ix+002h)		;9a77
	jr z,al_reves		;9a7b
	res 2,(ix+002h)		;9a7d
	jr el_siguiente_dibujo		;9a81
al_reves:
	set 2,(ix+002h)		;9a83
el_siguiente_dibujo:
	add ix,de		;9a87
	djnz cambia_un_dibujo		;9a89
	ret			;9a8b
se_pasa_del_borde:		; Entre una columna y su vecina del otro lado
	bit 7,(ix+003h)		;9a8c
	jr z,sale_por_el_borde		;9a90
	ld a,(ix+001h)		;9a92
	cp 008h		;9a95
	jr nz,entra		;9a97
	ld (ix+000h),0cfh		;9a99   ; lo quita
	ret			;9a9d
entra:
	cp d			;9a9e
	ret nz			;9a9f
	res 7,(ix+003h)		;9aa0
	ld (ix+001h),e		;9aa4
	ret			;9aa7
sale_por_el_borde:
	ld a,(ix+001h)		;9aa8
	cp h			;9aab
	ret nz			;9aac
	set 7,(ix+003h)		;9aad   ; se ha pasado: la otra mitad
	ld (ix+001h),l		;9ab1
	ret			;9ab4
mira_si_pisa:
	ld iy,0e0e1h		;9ab5   ; el jugador: linea
	call mira_el_suelo		;9ab9   ; ¿hay suelo?
	ret			;9abc
entre_margenes:
	call diferencia		;9abd   ; cuanto se separan
	jp m,no_esta		;9ac0   ; por debajo del menor
	ld b,c			;9ac3
	call diferencia		;9ac4   ; cuanto se separan
	jp p,no_esta		;9ac7   ; por encima del mayor
	or 0ffh		;9aca   ; si
	ret			;9acc
no_esta:
	and 000h		;9acd
	ret			;9acf
diferencia:
	ld a,(ix+000h)		;9ad0
	ld h,000h		;9ad3
	ld l,a			;9ad5
	ld d,000h		;9ad6
	bit 7,b		;9ad8
	jr z,resta		;9ada
	ld d,0ffh		;9adc   ; el margen es negativo
resta:
	ld e,b			;9ade
	and a			;9adf
	sbc hl,de		;9ae0
	ld d,000h		;9ae2
	ld e,(iy+000h)		;9ae4   ; linea
	and a			;9ae7
	sbc hl,de		;9ae8
	ret			;9aea
se_tocan:		; De alto y de ancho
	push ix		;9aeb
	push iy		;9aed
	push de			;9aef
	call entre_margenes		;9af0   ; ¿esta entre los dos margenes?
	pop bc			;9af3
	jr z,ya_se_sabe		;9af4
	inc ix		;9af6
	inc iy		;9af8
	call entre_margenes		;9afa   ; ¿esta entre los dos margenes?
ya_se_sabe:
	pop iy		;9afd
	pop ix		;9aff
	ret			;9b01
hay_suelo:		; Tres puntos debajo de los pies
	push bc			;9b02
	ld bc,01002h		;9b03
	call que_hay_ahi		;9b06   ; que caracter hay ahi
	cp 000h		;9b09
	jr nz,hay_suelo_fin		;9b0b
	ld bc,01008h		;9b0d
	call que_hay_ahi		;9b10   ; que caracter hay ahi
	cp 000h		;9b13
	jr nz,hay_suelo_fin		;9b15
	ld bc,0100dh		;9b17
	call que_hay_ahi		;9b1a   ; que caracter hay ahi
	cp 000h		;9b1d
hay_suelo_fin:
	pop bc			;9b1f
	ret			;9b20
peso_en_la_fabrica:
	ld a,(0e07dh)		;9b21   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	cp 040h		;9b24
	jr nz,L_9B2E		;9b26
	ld a,(0e084h)		;9b28   ; por que paso va el retroceso; 18h, parado
	cp 018h		;9b2b
	ret m			;9b2d
L_9B2E:
	ld iy,0e0cdh		;9b2e   ; la cuenta de la caida
	call cuenta_atras		;9b32   ; una cuenta atras que se recarga sola
	ret nz			;9b35
	ld a,(0e06eh)		;9b36   ; si esta en el suelo
	cp 000h		;9b39
	ret nz			;9b3b
	ld a,(0e07ch)		;9b3c   ; una espera al caer
	cp 000h		;9b3f
	jr z,cae_uno		;9b41
	dec a			;9b43
	ld (0e07ch),a		;9b44   ; una espera al caer
	ret			;9b47
cae_uno:
	ld iy,0e0e1h		;9b48   ; el jugador: linea
	call hay_suelo		;9b4c   ; ¿hay algo debajo?
	jr nz,llega_al_suelo		;9b4f
	inc (iy+000h)		;9b51   ; linea
	inc (iy+004h)		;9b54   ; el otro sprite: linea
	ret			;9b57
llega_al_suelo:
	ld a,000h		;9b58
	ld (0e084h),a		;9b5a   ; por que paso va el retroceso; 18h, parado
	ld a,(0e082h)		;9b5d   ; hacia donde mira
	and 020h		;9b60
	ld (0e082h),a		;9b62   ; hacia donde mira
	or 008h		;9b65
	ld (iy+002h),a		;9b67   ; dibujo
	add a,004h		;9b6a
	ld (iy+006h),a		;9b6c   ; el otro sprite: dibujo
	ld bc,01000h		;9b6f
	call que_hay_ahi		;9b72   ; que caracter hay ahi
	ld b,002h		;9b75
se_queda_encima:
	dec (iy+000h)		;9b77   ; linea
	dec (iy+004h)		;9b7a   ; el otro sprite: linea
	djnz se_queda_encima		;9b7d
	cp 000h		;9b7f
	jr z,mira_a_la_izquierda		;9b81
	ld a,000h		;9b83
	ld (0e07dh),a		;9b85   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	ret			;9b88
mira_a_la_izquierda:
	ld a,020h		;9b89
	ld (0e07dh),a		;9b8b   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	ret			;9b8e
sprites_a_la_vram:		; Los del jugador siempre delante; los demas empiezan cada vez por uno distinto
	ld hl,01c00h		;9b8f
	ld ix,0e0e1h		;9b92   ; el jugador: linea
	ld b,008h		;9b96
	call copia		;9b98   ; copia a la VRAM
	ld a,(0e15fh)		;9b9b   ; el estado del chip de video
	bit 6,a		;9b9e   ; ¿habia mas de cuatro en una linea?
	jr z,copia_los_demas		;9ba0
	and 01fh		;9ba2
	sub 002h		;9ba4
	ld b,a			;9ba6
	ld a,(0e083h)		;9ba7   ; por que sprite se empieza, para repartir el parpadeo
busca_por_donde_empezar:
	add a,004h		;9baa
	cp 06ch		;9bac   ; veintisiete sprites
	jr nz,uno_menos		;9bae
	ld a,000h		;9bb0
uno_menos:
	djnz busca_por_donde_empezar		;9bb2
	ld (0e083h),a		;9bb4   ; por que sprite se empieza, para repartir el parpadeo
copia_los_demas:
	ld hl,01c08h		;9bb7
	call para_escribir		;9bba   ; direccion de la VRAM, para escribir
	ld a,(0e083h)		;9bbd   ; por que sprite se empieza, para repartir el parpadeo
	ld c,01bh		;9bc0
	ld d,000h		;9bc2
un_sprite_de_los_demas:
	ld ix,0e0e9h		;9bc4   ; las dos recargas, o el muelle
	ld e,a			;9bc8
	add ix,de		;9bc9
	ld b,004h		;9bcb
	call copia_seguido		;9bcd   ; copia a la VRAM, desde donde estaba
	add a,004h		;9bd0
	cp 06ch		;9bd2
	jr nz,el_que_sigue		;9bd4
	ld a,000h		;9bd6
el_que_sigue:
	dec c			;9bd8
	jr nz,un_sprite_de_los_demas		;9bd9
	ret			;9bdb
recargas:		; Duran un rato y se van
	ld ix,0e0e9h		;9bdc   ; las dos recargas, o el muelle
	ld iy,0e073h		;9be0   ; lo que dura cada recarga
	ld b,002h		;9be4
una_recarga:
	ld a,(iy+000h)		;9be6   ; lo que dura cada recarga
	cp 078h		;9be9
	call z,aparece_la_recarga		;9beb   ; aparece
	cp 000h		;9bee
	jr z,sigue_la_recarga		;9bf0
	dec (iy+000h)		;9bf2   ; lo que dura cada recarga
	jr nz,sigue_la_recarga		;9bf5
	ld (ix+000h),0cfh		;9bf7   ; lo quita
sigue_la_recarga:
	push iy		;9bfb
	call anima_el_muelle		;9bfd   ; lo anima
	pop iy		;9c00
	inc iy		;9c02
	ld de,00004h		;9c04   ; cuatro bytes por sprite
	add ix,de		;9c07
	djnz una_recarga		;9c09
	ret			;9c0b
aparece_la_recarga:
	push af			;9c0c
	ld a,(ix+003h)		;9c0d   ; color
	ld (ix+000h),a		;9c10   ; linea
	ld (ix+003h),00fh		;9c13   ; color
	pop af			;9c17
	ret			;9c18
el_muelle:		; Va con el vehiculo
	ld ix,0e0e9h		;9c19   ; las dos recargas, o el muelle
	ld a,(0e146h)		;9c1d   ; el vehiculo: cuatro sprites
	add a,008h		;9c20
	ld (ix+001h),a		;9c22   ; columna
anima_el_muelle:
	ld iy,0e034h		;9c25   ; la cuenta del muelle
	call cuenta_atras		;9c29   ; una cuenta atras que se recarga sola
	ret nz			;9c2c
	ld iy,0e036h		;9c2d   ; el dibujo del muelle
	call cuenta_atras		;9c31   ; una cuenta atras que se recarga sola
	ld iy,08e7ch		;9c34
	ld d,000h		;9c38
	ld e,a			;9c3a
	add iy,de		;9c3b
	ld a,(iy+000h)		;9c3d
	ld (ix+002h),a		;9c40   ; dibujo
	ret			;9c43
se_puede_pisar:
	cp 000h		;9c44
	ret z			;9c46   ; aire
	cp 0beh		;9c47
	ret z			;9c49
	cp 0bfh		;9c4a
	ret z			;9c4c
	cp 0c0h		;9c4d
	ret z			;9c4f
	ld b,038h		;9c50
	ld c,061h		;9c52
letra_a_letra:
	cp c			;9c54
	ret z			;9c55
	inc c			;9c56
	djnz letra_a_letra		;9c57   ; o cualquiera de las letras
	ret			;9c59
es_pared:
	cp 000h		;9c5a
	ret z			;9c5c   ; aire
	cp 0ffh		;9c5d
	ret z			;9c5f
	cp 017h		;9c60   ; ladrillos
	ret z			;9c62
	cp 018h		;9c63
	ret z			;9c65
	cp 019h		;9c66
	ret z			;9c68
	cp 01ah		;9c69
	ret			;9c6b
explosiones:
	ld ix,0e109h		;9c6c   ; la explosion grande
	ld hl,0e07bh		;9c70   ; lo que dura la explosion grande
	ld bc,0dce0h		;9c73
	ld de,0e4e8h		;9c76
	call un_paso_de_explosion		;9c79   ; un paso de la explosion
	ld ix,0e0f1h		;9c7c   ; las tres explosiones de los enemigos
	ld hl,0e075h		;9c80   ; lo que dura cada explosion
	ld b,003h		;9c83
explosion_de_enemigo:
	push bc			;9c85
	ld bc,0484ch		;9c86
	ld de,05054h		;9c89
	call un_paso_de_explosion		;9c8c   ; un paso de la explosion
	pop bc			;9c8f
	ld de,00004h		;9c90   ; cuatro bytes por sprite
	add ix,de		;9c93
	inc hl			;9c95
	djnz explosion_de_enemigo		;9c96
	ld ix,0e0fdh		;9c98   ; las otras tres explosiones
	ld hl,0e078h		;9c9c   ; lo que dura cada explosion de las otras
	ld b,003h		;9c9f
explosion_de_bomba:
	push bc			;9ca1
	ld bc,0ecf0h		;9ca2
	ld de,0f4f8h		;9ca5
	call un_paso_de_explosion		;9ca8   ; un paso de la explosion
	pop bc			;9cab
	ld de,00004h		;9cac   ; cuatro bytes por sprite
	add ix,de		;9caf
	inc hl			;9cb1
	djnz explosion_de_bomba		;9cb2
	ret			;9cb4
un_paso_de_explosion:		; Cuatro dibujos, de diez en diez
	ld a,(hl)			;9cb5
	cp 000h		;9cb6
	ret z			;9cb8   ; no hay ninguna
	dec (hl)			;9cb9
	cp 028h		;9cba
	call z,primer_dibujo		;9cbc   ; el primer dibujo
	cp 01eh		;9cbf
	call z,segundo_dibujo		;9cc1   ; el segundo
	cp 014h		;9cc4
	call z,tercer_dibujo		;9cc6   ; el tercero
	cp 00ah		;9cc9
	call z,cuarto_dibujo		;9ccb   ; el cuarto
	cp 001h		;9cce
	ret nz			;9cd0
	ld (ix+000h),0cfh		;9cd1   ; lo quita
	ret			;9cd5
primer_dibujo:
	push af			;9cd6
	ld (ix+002h),b		;9cd7   ; dibujo
	pop af			;9cda
	ret			;9cdb
segundo_dibujo:
	push af			;9cdc
	ld (ix+002h),c		;9cdd   ; dibujo
	pop af			;9ce0
	ret			;9ce1
tercer_dibujo:
	push af			;9ce2
	ld (ix+002h),d		;9ce3   ; dibujo
	pop af			;9ce6
	ret			;9ce7
cuarto_dibujo:
	push af			;9ce8
	ld (ix+002h),e		;9ce9   ; dibujo
	pop af			;9cec
	ret			;9ced
flota:		; En el mar no se cae: se sube
	ld a,(0e07dh)		;9cee   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	cp 060h		;9cf1
	jr nz,L_9CFB		;9cf3
	ld a,(0e084h)		;9cf5   ; por que paso va el retroceso; 18h, parado
	cp 018h		;9cf8
	ret m			;9cfa
L_9CFB:
	ld iy,0e0cdh		;9cfb   ; la cuenta de la caida
	call cuenta_atras		;9cff   ; una cuenta atras que se recarga sola
	ret nz			;9d02
	ld iy,0e0e1h		;9d03   ; el jugador: linea
	dec (iy+000h)		;9d07   ; linea
	dec (iy+004h)		;9d0a   ; el otro sprite: linea
	ret			;9d0d
colores_de_la_sala:
	ld iy,0e02eh		;9d0e   ; la cuenta de los colores de la sala
	call cuenta_atras		;9d12   ; una cuenta atras que se recarga sola
	ret nz			;9d15
	ld iy,0e030h		;9d16   ; el color de un marco
	ld hl,02548h		;9d1a   ; en los colores de los caracteres
	call pinta_un_marco		;9d1d   ; un marco
	ld iy,0e032h		;9d20   ; el color del otro
	ld hl,02550h		;9d24   ; en los colores de los caracteres
	call pinta_un_marco		;9d27   ; un marco
	ret			;9d2a
pinta_un_marco:
	call cuenta_atras		;9d2b   ; una cuenta atras que se recarga sola
	ld ix,08ec2h		;9d2e   ; colores de los marcos
	ld d,000h		;9d32
	ld e,a			;9d34
	add ix,de		;9d35
	ld a,(ix+000h)		;9d37
	ld b,003h		;9d3a
un_tercio:
	push bc			;9d3c
	push hl			;9d3d
	ld de,00010h		;9d3e
	ld b,008h		;9d41
un_caracter:
	push bc			;9d43
	call para_escribir		;9d44   ; direccion de la VRAM, para escribir
	ld b,008h		;9d47   ; ocho lineas
	call llena		;9d49   ; llena
	add hl,de			;9d4c
	pop bc			;9d4d
	djnz un_caracter		;9d4e
	ld de,00800h		;9d50
	pop hl			;9d53
	add hl,de			;9d54
	pop bc			;9d55
	djnz un_tercio		;9d56
	ret			;9d58
brillo_de_las_barras:
	ld iy,0e02ch		;9d59   ; la cuenta de los brillos de las barras
	call cuenta_atras		;9d5d   ; una cuenta atras que se recarga sola
	ret nz			;9d60
	ld hl,01aa2h		;9d61   ; fila 21, columna 2
	ld bc,00a9eh		;9d64
	call corre_el_brillo		;9d67   ; el brillo de una barra
	jp 0e09eh		;9d6a   ; la escena: el brillo de la barra de saltos
brillo_de_la_puerta:
	ld a,(0e001h)		;9d6d   ; la escena, desde 0; las cuatro se repiten
	cp 000h		;9d70
	ret z			;9d72
	ld hl,01802h		;9d73   ; fila 0, columna 2
	ld bc,01bbah		;9d76
	call corre_el_brillo		;9d79   ; el brillo de una barra
nada:
	ret			;9d7c
corre_el_brillo:
	call para_leer		;9d7d   ; direccion de la VRAM, para leer
	in a,(098h)		;9d80   ; un byte de la VRAM
	cp 09fh		;9d82
	ret z			;9d84
	cp c			;9d85
	jr nz,el_siguiente_color		;9d86
	sub 002h		;9d88
el_siguiente_color:
	inc a			;9d8a
	call para_escribir		;9d8b   ; direccion de la VRAM, para escribir
	out (098h),a		;9d8e   ; un byte a la VRAM
	inc hl			;9d90
	djnz corre_el_brillo		;9d91
	ret			;9d93
robots_en_los_huecos:		; A veces suben por donde no hay suelo
	ld ix,0e115h		;9d94   ; los cuatro enemigos
	ld iy,0e168h		;9d98   ; como va cada enemigo: bit 0, hacia la izquierda
	ld de,00004h		;9d9c   ; cuatro bytes por sprite
	ld b,e			;9d9f
un_robot:
	ld a,(ix+000h)		;9da0   ; linea
	cp 088h		;9da3
	jr nz,otro_robot		;9da5
	ld a,(ix+001h)		;9da7   ; columna
	cp 028h		;9daa
	jr z,uno_de_los_huecos		;9dac
	cp 060h		;9dae
	jr z,uno_de_los_huecos		;9db0
	cp 090h		;9db2
	jr z,uno_de_los_huecos		;9db4
	cp 0c8h		;9db6
	jr nz,otro_robot		;9db8
uno_de_los_huecos:
	call azar		;9dba   ; un numero de la lista del azar
	cp 005h		;9dbd
	jp p,otro_robot		;9dbf
	set 2,(iy+000h)		;9dc2   ; como va cada enemigo: bit 0, hacia la izquierda
otro_robot:
	add ix,de		;9dc6
	inc iy		;9dc8
	djnz un_robot		;9dca
	ret			;9dcc
peso_en_el_aire:
	ld a,(0e07dh)		;9dcd   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	cp 040h		;9dd0
	jr nz,L_9DDA		;9dd2
	ld a,(0e084h)		;9dd4   ; por que paso va el retroceso; 18h, parado
	cp 018h		;9dd7
	ret m			;9dd9
L_9DDA:
	ld iy,0e0cdh		;9dda   ; la cuenta de la caida
	call cuenta_atras		;9dde   ; una cuenta atras que se recarga sola
	ret nz			;9de1
	ld iy,0e0e1h		;9de2   ; el jugador: linea
	ld a,(iy+000h)		;9de6   ; linea
	cp 08fh		;9de9
	ret z			;9deb
	inc (iy+000h)		;9dec   ; linea
	inc (iy+004h)		;9def   ; el otro sprite: linea
	ret			;9df2
mira_si_esta_en_tierra:
	ld hl,0e06eh		;9df3   ; si esta en el suelo
	ld (hl),000h		;9df6   ; si esta en el suelo
	ld a,(0e0e1h)		;9df8   ; el jugador: linea
	cp 08fh		;9dfb
	ret nz			;9dfd
	ld (hl),001h		;9dfe   ; si esta en el suelo
	ret			;9e00
mueve_burbujas:
	ld ix,0e10dh		;9e01   ; las dos bombas
	ld iy,0e063h		;9e05   ; la velocidad de cada bomba
	ld b,002h		;9e09
	ld de,00004h		;9e0b   ; cuatro bytes por sprite
una_burbuja:
	ld a,(ix+000h)		;9e0e   ; linea
	cp 0cfh		;9e11   ; CFh: no esta
	jr z,la_otra_burbuja		;9e13
	call cambia_de_altura		;9e15   ; lo sube o lo baja
	ld a,(ix+001h)		;9e18   ; columna
	bit 7,(iy+000h)		;9e1b   ; la velocidad de cada bomba
	call z,burbuja_a_la_derecha		;9e1f   ; a la derecha
	bit 7,(iy+000h)		;9e22   ; la velocidad de cada bomba
	call nz,burbuja_a_la_izquierda		;9e26   ; a la izquierda
la_otra_burbuja:
	inc iy		;9e29
	add ix,de		;9e2b
	djnz una_burbuja		;9e2d
	ret			;9e2f
burbuja_a_la_derecha:
	cp 0e8h		;9e30
	jr z,se_va		;9e32
	inc (ix+001h)		;9e34   ; columna
	ret			;9e37
burbuja_a_la_izquierda:
	cp 008h		;9e38
	jr z,se_va		;9e3a
	dec (ix+001h)		;9e3c   ; columna
	ret			;9e3f
se_va:
	ld (ix+000h),0cfh		;9e40   ; lo quita
	ret			;9e44
los_pulpos_disparan:		; Al llegar a la pared
	ld ix,0e115h		;9e45   ; los cuatro enemigos
	ld iy,0e168h		;9e49   ; como va cada enemigo: bit 0, hacia la izquierda
	ld de,00004h		;9e4d   ; cuatro bytes por sprite
	ld b,002h		;9e50
un_pulpo:
	ld a,(ix+000h)		;9e52   ; linea
	cp 0cfh		;9e55   ; CFh: no esta
	jr z,el_otro_pulpo		;9e57
	bit 7,(ix+003h)		;9e59   ; color
	jr nz,el_otro_pulpo		;9e5d
	ld c,a			;9e5f
	ld a,(ix+001h)		;9e60   ; columna
	bit 0,(iy+000h)		;9e63   ; como va cada enemigo: bit 0, hacia la izquierda
	call z,desde_la_izquierda		;9e67   ; si ha llegado desde la izquierda
	bit 0,(iy+000h)		;9e6a   ; como va cada enemigo: bit 0, hacia la izquierda
	call nz,desde_la_derecha		;9e6e   ; o desde la derecha
el_otro_pulpo:
	inc iy		;9e71
	add ix,de		;9e73
	djnz un_pulpo		;9e75
	ret			;9e77
desde_la_izquierda:
	cp 010h		;9e78
	ret nz			;9e7a
	ld h,01ah		;9e7b
	jr sale_una_burbuja		;9e7d
desde_la_derecha:
	cp 0f0h		;9e7f
	ret nz			;9e81
	ld h,0e6h		;9e82
sale_una_burbuja:
	push ix		;9e84
	push iy		;9e86
	push bc			;9e88
	ld ix,0e10dh		;9e89   ; las dos bombas
	ld iy,0e063h		;9e8d   ; la velocidad de cada bomba
	ld a,(0e159h)		;9e91   ; cuantas bombas puede haber
	ld b,a			;9e94
busca_burbuja:
	ld a,(ix+000h)		;9e95   ; linea
	cp 0cfh		;9e98   ; CFh: no esta
	jr z,esta_burbuja		;9e9a
	inc iy		;9e9c
	add ix,de		;9e9e
	djnz busca_burbuja		;9ea0
	jr fin_de_la_burbuja		;9ea2
esta_burbuja:
	ld (ix+000h),c		;9ea4   ; linea
	ld (ix+001h),h		;9ea7   ; columna
	ld (iy+000h),h		;9eaa   ; la velocidad de cada bomba
fin_de_la_burbuja:
	pop bc			;9ead
	pop iy		;9eae
	pop ix		;9eb0
	ret			;9eb2
mira_a_la_derecha:
	push bc			;9eb3
	ld bc,00010h		;9eb4
	call que_hay_ahi		;9eb7   ; que caracter hay ahi
	call se_puede_pisar		;9eba   ; ¿se puede pisar?
	jr nz,mira_a_la_derecha_fin		;9ebd
	ld bc,00810h		;9ebf
	call que_hay_ahi		;9ec2   ; que caracter hay ahi
	call se_puede_pisar		;9ec5   ; ¿se puede pisar?
	jr nz,mira_a_la_derecha_fin		;9ec8
	ld bc,00f10h		;9eca
	call que_hay_ahi		;9ecd   ; que caracter hay ahi
	call se_puede_pisar		;9ed0   ; ¿se puede pisar?
mira_a_la_derecha_fin:
	pop bc			;9ed3
	ret			;9ed4
pared_a_la_derecha:
	push bc			;9ed5
	ld bc,00010h		;9ed6
	call que_hay_ahi		;9ed9   ; que caracter hay ahi
	call es_pared		;9edc   ; ¿es pared?
	jr nz,pared_a_la_derecha_fin		;9edf
	ld bc,00810h		;9ee1
	call que_hay_ahi		;9ee4   ; que caracter hay ahi
	call es_pared		;9ee7   ; ¿es pared?
	jr nz,pared_a_la_derecha_fin		;9eea
	ld bc,00f10h		;9eec
	call que_hay_ahi		;9eef   ; que caracter hay ahi
	call es_pared		;9ef2   ; ¿es pared?
pared_a_la_derecha_fin:
	pop bc			;9ef5
	ret			;9ef6
que_hay_ahi:		; B, puntos hacia abajo; C, puntos a la derecha
	ld a,(iy+000h)		;9ef7
	add a,b			;9efa   ; entre ocho
	srl a		;9efb
	srl a		;9efd
	srl a		;9eff
	ld d,000h		;9f01
	ld e,a			;9f03
	call por_32		;9f04   ; por 32
	ld a,(iy+001h)		;9f07
	add a,c			;9f0a   ; entre ocho
	srl a		;9f0b
	srl a		;9f0d
	srl a		;9f0f
	ld h,000h		;9f11
	ld l,a			;9f13
	add hl,de			;9f14
	ex de,hl			;9f15
	ld hl,01800h		;9f16   ; fila 0, columna 0
	add hl,de			;9f19
	call para_leer		;9f1a   ; direccion de la VRAM, para leer
	in a,(098h)		;9f1d   ; un byte de la VRAM
	nop			;9f1f
	nop			;9f20
	ret			;9f21
mueve_bombas:		; Con su velocidad, de lado y hacia abajo
	ld ix,0e10dh		;9f22   ; las dos bombas
	ld iy,0e063h		;9f26   ; la velocidad de cada bomba
	ld b,002h		;9f2a
una_bomba:
	ld a,(ix+000h)		;9f2c   ; linea
	cp 0cfh		;9f2f   ; CFh: no esta
	jr z,la_otra_bomba		;9f31
	ld d,(iy+000h)		;9f33   ; la velocidad de cada bomba
	add a,d			;9f36
	ld (ix+000h),a		;9f37   ; linea
	ld d,(iy+001h)		;9f3a   ; la velocidad de cada bomba
	ld a,(ix+001h)		;9f3d   ; columna
	add a,d			;9f40
	ld (ix+001h),a		;9f41   ; columna
	ld e,a			;9f44
	ld hl,030f0h		;9f45   ; en los colores de los caracteres
	bit 7,d		;9f48
	jr z,mira_hasta_donde		;9f4a
	ld hl,0d000h		;9f4c
mira_hasta_donde:
	cp h			;9f4f
	call z,deja_de_caer		;9f50   ; deja de caer
	ld a,e			;9f53
	cp l			;9f54
	call z,bomba_fuera		;9f55   ; fuera la bomba
la_otra_bomba:
	ld de,00004h		;9f58   ; cuatro bytes por sprite
	add ix,de		;9f5b
	add iy,de		;9f5d
	djnz una_bomba		;9f5f
	ret			;9f61
bomba_fuera:
	ld (ix+000h),0cfh		;9f62   ; lo quita
	ret			;9f66
deja_de_caer:		; Y va el doble de deprisa
	ld (iy+000h),000h		;9f67   ; la velocidad de cada bomba
	ld a,(iy+001h)		;9f6b   ; la velocidad de cada bomba
	add a,a			;9f6e
	ld (iy+001h),a		;9f6f   ; la velocidad de cada bomba
	ret			;9f72
bombas_te_buscan:
	ld iy,0e155h		;9f73   ; la cuenta de los enemigos
	call cuenta_atras		;9f77   ; una cuenta atras que se recarga sola
	ret nz			;9f7a
	ld ix,0e0e1h		;9f7b   ; el jugador: linea
	ld iy,0e10dh		;9f7f   ; las dos bombas
	ld de,00004h		;9f83   ; cuatro bytes por sprite
	ld b,002h		;9f86
una_bomba_te_busca:
	ld a,(iy+000h)		;9f88   ; linea
	cp 0cfh		;9f8b   ; CFh: no esta
	jr z,la_otra_te_busca		;9f8d
	cp (ix+000h)		;9f8f   ; linea
	jp p,bomba_sube		;9f92
	inc (iy+000h)		;9f95   ; linea
	jr la_otra_te_busca		;9f98
bomba_sube:
	dec (iy+000h)		;9f9a   ; linea
la_otra_te_busca:
	add iy,de		;9f9d
	djnz una_bomba_te_busca		;9f9f
	ret			;9fa1
los_helicopteros_disparan:		; Al llegar a la pared, desde la segunda vuelta
	ld a,(0e001h)		;9fa2   ; la escena, desde 0; las cuatro se repiten
	cp 000h		;9fa5
	ret z			;9fa7
	ld ix,0e115h		;9fa8   ; los cuatro enemigos
	ld iy,0e168h		;9fac   ; como va cada enemigo: bit 0, hacia la izquierda
	ld b,002h		;9fb0
un_helicoptero:
	ld a,(ix+000h)		;9fb2   ; linea
	cp 0cfh		;9fb5   ; CFh: no esta
	jr z,el_otro_helicoptero		;9fb7
	bit 7,(ix+003h)		;9fb9   ; color
	jr nz,el_otro_helicoptero		;9fbd
	add a,008h		;9fbf
	ld c,a			;9fc1
	ld a,(ix+001h)		;9fc2   ; columna
	bit 0,(iy+000h)		;9fc5   ; como va cada enemigo: bit 0, hacia la izquierda
	call z,misil_a_la_derecha		;9fc9
	bit 0,(iy+000h)		;9fcc   ; como va cada enemigo: bit 0, hacia la izquierda
	call nz,misil_a_la_izquierda		;9fd0
el_otro_helicoptero:
	inc iy		;9fd3
	ld de,00004h		;9fd5   ; cuatro bytes por sprite
	add ix,de		;9fd8
	djnz un_helicoptero		;9fda
	ret			;9fdc
misil_a_la_derecha:
	cp 010h		;9fdd
	ret nz			;9fdf
	push bc			;9fe0
	push iy		;9fe1
	call ruido_misil		;9fe3   ; el ruido del misil
	pop iy		;9fe6
	pop bc			;9fe8
	ld hl,00114h		;9fe9   ; empieza en la columna 20, y hacia la derecha
	ld d,0c8h		;9fec
	jr sale_un_misil		;9fee
misil_a_la_izquierda:
	cp 0f0h		;9ff0
	ret nz			;9ff2
	push bc			;9ff3
	push iy		;9ff4
	call ruido_misil		;9ff6   ; el ruido del misil
	pop iy		;9ff9
	pop bc			;9ffb
	ld hl,0ffech		;9ffc   ; empieza en la 236, y hacia la izquierda
	ld d,0cch		;9fff
sale_un_misil:
	push ix		;a001
	push iy		;a003
	push bc			;a005
	push de			;a006
	ld ix,0e10dh		;a007   ; las dos bombas
	ld iy,0e063h		;a00b   ; la velocidad de cada bomba
	ld a,(0e159h)		;a00f   ; cuantas bombas puede haber
	ld b,a			;a012
busca_misil:
	ld a,(ix+000h)		;a013   ; linea
	cp 0cfh		;a016   ; CFh: no esta
	jr z,este_misil		;a018
	ld de,00004h		;a01a   ; cuatro bytes por sprite
	add ix,de		;a01d
	add iy,de		;a01f
	djnz busca_misil		;a021
	pop de			;a023
	jr fin_del_misil		;a024
este_misil:
	pop de			;a026
	ld (iy+000h),001h		;a027   ; la velocidad de cada bomba
	ld (iy+001h),h		;a02b   ; la velocidad de cada bomba
	ld (ix+000h),c		;a02e   ; linea
	ld (ix+001h),l		;a031   ; columna
	ld (ix+002h),d		;a034   ; dibujo
fin_del_misil:
	pop bc			;a037
	pop iy		;a038
	pop ix		;a03a
	ret			;a03c
mueve_vasijas:
	call mueve_los_cuatro		;a03d   ; los mueve
	call mueve_los_cuatro		;a040   ; los mueve
	ret			;a043
saca_vasijas:
	ld hl,(0e1a1h)		;a044   ; lo que falta para la oleada
	ld a,h			;a047
	or l			;a048
	ret z			;a049
	ld hl,0e07eh		;a04a   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	bit 6,(hl)		;a04d   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	ret z			;a04f
	ld iy,0e03bh		;a050   ; la cuenta de las vasijas
	call cuenta_atras		;a054   ; una cuenta atras que se recarga sola
	ret nz			;a057
	ld ix,0e125h		;a058   ; las vasijas de la oleada, o los tesoros del mar
	ld iy,0e170h		;a05c   ; como va cada vasija o tesoro
	ld de,00004h		;a060   ; cuatro bytes por sprite
	ld b,004h		;a063
busca_vasija:
	ld a,(ix+000h)		;a065   ; linea
	cp 0cfh		;a068   ; CFh: no esta
	jr z,esta_vasija		;a06a
	add ix,de		;a06c
	inc iy		;a06e
	djnz busca_vasija		;a070
	ret			;a072
esta_vasija:
	ld hl,08eafh		;a073   ; alturas de la oleada
	call altura_al_azar		;a076   ; una altura al azar
	ld (ix+000h),a		;a079   ; linea
	ld (ix+001h),0ffh		;a07c   ; columna
	ld (ix+002h),0c0h		;a080   ; dibujo
	res 7,(ix+003h)		;a084   ; color
	set 0,(iy+000h)		;a088   ; como va cada vasija o tesoro
	ld a,(0e07eh)		;a08c   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	bit 0,a		;a08f
	ret z			;a091
	ld (ix+001h),009h		;a092   ; columna
	ld (ix+002h),0b0h		;a096   ; dibujo
	set 7,(ix+003h)		;a09a   ; color
	res 0,(iy+000h)		;a09e   ; como va cada vasija o tesoro
	ret			;a0a2
la_oleada:
	ld ix,0e07eh		;a0a3   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	ld hl,(0e1a1h)		;a0a7   ; lo que falta para la oleada
	ld a,h			;a0aa
	or l			;a0ab
	jr z,quedan_vasijas		;a0ac
	dec hl			;a0ae
	ld (0e1a1h),hl		;a0af   ; lo que falta para la oleada
	ld bc,00200h		;a0b2   ; a los 512, empieza
	and a			;a0b5
	sbc hl,bc		;a0b6
	ret nz			;a0b8   ; aun no
	call ruido_oleada		;a0b9   ; la musica de la oleada
	ld hl,08ebeh		;a0bc   ; colores de la oleada
	ld d,000h		;a0bf
	ld a,(0e0cfh)		;a0c1   ; lo que falta para pasar la escena
	ld e,a			;a0c4
	add hl,de			;a0c5
	ld a,(hl)			;a0c6
	ld iy,0e125h		;a0c7   ; las vasijas de la oleada, o los tesoros del mar
	ld (iy+003h),a		;a0cb   ; color
	ld (iy+007h),a		;a0ce   ; el otro sprite: color
	ld (iy+00bh),a		;a0d1   ; el segundo sprite: color
	ld (iy+00fh),a		;a0d4   ; el cuarto: color
	set 6,(ix+000h)		;a0d7   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	set 7,(ix+000h)		;a0db   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	set 0,(ix+000h)		;a0df   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	call azar		;a0e3   ; un numero de la lista del azar
	bit 0,a		;a0e6
	ret z			;a0e8
	res 0,(ix+000h)		;a0e9   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	ret			;a0ed
quedan_vasijas:
	ld hl,0e125h		;a0ee   ; las vasijas de la oleada, o los tesoros del mar
	ld de,00004h		;a0f1   ; cuatro bytes por sprite
	ld b,004h		;a0f4
mira_vasija:
	ld a,(hl)			;a0f6   ; las vasijas de la oleada, o los tesoros del mar
	cp 0cfh		;a0f7   ; CFh: no esta
	ret nz			;a0f9
	add hl,de			;a0fa
	djnz mira_vasija		;a0fb
	res 6,(ix+000h)		;a0fd   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	res 7,(ix+000h)		;a101   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	ld hl,00400h		;a105
	ld (0e1a1h),hl		;a108   ; lo que falta para la oleada
	ld hl,0e0cfh		;a10b   ; lo que falta para pasar la escena
	dec (hl)			;a10e   ; lo que falta para pasar la escena
	ret nz			;a10f
	ld a,003h		;a110   ; la ultima: sala acabada
	ld (0e1b1h),a		;a112   ; lo que esta haciendo: 0, jugar; 2, morir; 3, pasar; AAh, la portada; BBh, el letrero de antes
	ret			;a115
aletean_los_de_la_sala:
	ld iy,0e0d0h		;a116   ; la cuenta del aleteo de los enemigos
	ld ix,0e115h		;a11a   ; los cuatro enemigos
	ld b,004h		;a11e
	call aletea		;a120   ; cambia de dibujo a los enemigos
	ret			;a123
deja_recarga:
	push ix		;a124
	ld ix,0e0e9h		;a126   ; las dos recargas, o el muelle
	ld iy,0e073h		;a12a   ; lo que dura cada recarga
	ld de,00004h		;a12e   ; cuatro bytes por sprite
	ld b,002h		;a131
busca_recarga:
	ld a,(ix+000h)		;a133   ; linea
	cp 0cfh		;a136   ; CFh: no esta
	jr nz,la_otra_recarga		;a138
	ld (iy+000h),080h		;a13a   ; lo que dura cada recarga
	ld (ix+003h),h		;a13e   ; color
	ld (ix+001h),l		;a141   ; columna
	pop ix		;a144
	ret			;a146
la_otra_recarga:
	inc iy		;a147
	add ix,de		;a149
	djnz busca_recarga		;a14b
	pop ix		;a14d
	ret			;a14f
enemigos_te_buscan:
	ld a,(0e07eh)		;a150   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	and 0c0h		;a153
	jp nz,se_dispersan		;a155
	ld iy,0e155h		;a158   ; la cuenta de los enemigos
	call cuenta_atras		;a15c   ; una cuenta atras que se recarga sola
	jr nz,te_buscan_de_lado		;a15f
	ld ix,0e0e1h		;a161   ; el jugador: linea
	ld iy,0e115h		;a165   ; los cuatro enemigos
	call cambian_de_altura		;a169   ; cambian de altura
te_buscan_de_lado:
	ld iy,0e157h		;a16c   ; la segunda cuenta de los enemigos
	call cuenta_atras		;a170   ; una cuenta atras que se recarga sola
	ret nz			;a173
	ld ix,0e0e1h		;a174   ; el jugador: linea
	ld iy,0e115h		;a178   ; los cuatro enemigos
	call cambian_de_columna		;a17c   ; y de columna
	ret			;a17f
cambian_de_altura:
	ld b,004h		;a180
uno_cambia_de_altura:
	ld a,(iy+000h)		;a182   ; linea
	cp 0cfh		;a185   ; CFh: no esta
	jr z,otro_de_altura		;a187
	ld h,000h		;a189
	ld l,(ix+000h)		;a18b   ; linea
	ld d,000h		;a18e
	ld e,(iy+000h)		;a190   ; linea
	and a			;a193
	sbc hl,de		;a194
	jp m,uno_sube		;a196
	inc (iy+000h)		;a199   ; linea
	jr otro_de_altura		;a19c
uno_sube:
	dec (iy+000h)		;a19e   ; linea
otro_de_altura:
	ld de,00004h		;a1a1   ; cuatro bytes por sprite
	add iy,de		;a1a4
	djnz uno_cambia_de_altura		;a1a6
	ret			;a1a8
cambian_de_columna:
	ld b,004h		;a1a9
uno_de_columna:
	ld a,(iy+000h)		;a1ab   ; linea
	cp 0cfh		;a1ae   ; CFh: no esta
	jr z,otro_de_columna		;a1b0
	ld h,000h		;a1b2
	ld l,(ix+001h)		;a1b4   ; columna
	ld d,000h		;a1b7
	ld e,(iy+001h)		;a1b9   ; columna
	and a			;a1bc
	sbc hl,de		;a1bd
	jp m,uno_a_la_izquierda		;a1bf
	inc (iy+001h)		;a1c2   ; columna
	jr otro_de_columna		;a1c5
uno_a_la_izquierda:
	dec (iy+001h)		;a1c7   ; columna
otro_de_columna:
	ld de,00004h		;a1ca   ; cuatro bytes por sprite
	add iy,de		;a1cd
	djnz uno_de_columna		;a1cf
	ret			;a1d1
se_dispersan:		; Cada uno hacia una esquina
	ld ix,0e115h		;a1d2   ; los cuatro enemigos
	ld c,000h		;a1d6
	ld de,00004h		;a1d8   ; cuatro bytes por sprite
	ld a,(ix+000h)		;a1db   ; linea
	cp 0cfh		;a1de   ; CFh: no esta
	jr z,el_segundo_se_va		;a1e0
	inc (ix+000h)		;a1e2   ; linea
	inc (ix+001h)		;a1e5   ; columna
	call mira_si_se_ha_ido		;a1e8   ; ¿ha salido?
el_segundo_se_va:
	add ix,de		;a1eb
	ld a,(ix+000h)		;a1ed   ; linea
	cp 0cfh		;a1f0   ; CFh: no esta
	jr z,el_tercero_se_va		;a1f2
	inc (ix+000h)		;a1f4   ; linea
	dec (ix+001h)		;a1f7   ; columna
	call mira_si_se_ha_ido		;a1fa   ; ¿ha salido?
el_tercero_se_va:
	add ix,de		;a1fd
	ld a,(ix+000h)		;a1ff   ; linea
	cp 0cfh		;a202   ; CFh: no esta
	jr z,el_cuarto_se_va		;a204
	dec (ix+000h)		;a206   ; linea
	inc (ix+001h)		;a209   ; columna
	call mira_si_se_ha_ido		;a20c   ; ¿ha salido?
el_cuarto_se_va:
	add ix,de		;a20f
	ld a,(ix+000h)		;a211   ; linea
	cp 0cfh		;a214   ; CFh: no esta
	jr z,quedan_por_irse		;a216
	dec (ix+000h)		;a218   ; linea
	dec (ix+001h)		;a21b   ; columna
	call mira_si_se_ha_ido		;a21e   ; ¿ha salido?
quedan_por_irse:
	ld a,c			;a221
	cp 000h		;a222
	ret nz			;a224
	ld hl,0e07eh		;a225   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	res 7,(hl)		;a228   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	ret			;a22a
mira_si_se_ha_ido:
	ld a,(ix+000h)		;a22b   ; linea
	cp 0ffh		;a22e
	jr z,se_ha_ido		;a230
	cp 091h		;a232
	jr z,se_ha_ido		;a234
	ld a,(ix+001h)		;a236   ; columna
	cp 000h		;a239
	jr z,se_ha_ido		;a23b
	cp 0f0h		;a23d
	jr nz,cuenta_uno		;a23f
se_ha_ido:
	ld (ix+000h),0cfh		;a241   ; lo quita
cuenta_uno:
	inc c			;a245
	ret			;a246
hacia_ti_casi_siempre:
	push bc			;a247
	ld b,002h		;a248
	jr de_que_lado_estas		;a24a
hacia_ti:
	push bc			;a24c
	ld b,000h		;a24d
de_que_lado_estas:
	res 0,(iy+000h)		;a24f
	ld h,000h		;a253
	ld d,h			;a255
	ld e,a			;a256
	and a			;a257
	sbc hl,de		;a258   ; ¿esta a tu derecha o a tu izquierda?
	jp m,a_veces_al_reves		;a25a
	set 0,(iy+000h)		;a25d
a_veces_al_reves:
	call azar		;a261   ; un numero de la lista del azar
	cp b			;a264
	pop bc			;a265
	ret p			;a266   ; a veces, por sorteo, se equivoca de lado
	ld a,(iy+000h)		;a267
	xor 001h		;a26a
	ld (iy+000h),a		;a26c
	ret			;a26f
cambia_de_altura:		; Cada tantos puntos, a sorteo: sigue, sube o baja
	ld a,(ix+001h)		;a270
	ld hl,0e15eh		;a273   ; cada cuantos puntos cambian de altura
	and (hl)			;a276   ; cada cuantos puntos cambian de altura
	cp (hl)			;a277   ; cada cuantos puntos cambian de altura
	jr nz,sube_o_baja		;a278
	ld (iy+004h),000h		;a27a
	call azar		;a27e   ; un numero de la lista del azar
	cp 003h		;a281
	jp m,sube_o_baja		;a283
	inc (iy+004h)		;a286
	cp 007h		;a289
	jp p,sube_o_baja		;a28b
	inc (iy+004h)		;a28e
sube_o_baja:
	ld a,(iy+004h)		;a291
	cp 002h		;a294
	ret z			;a296
	cp 001h		;a297
	jr nz,sube_o_baja_2		;a299
	ld a,(0e0d3h)		;a29b   ; lo mas arriba
	cp (ix+000h)		;a29e
	ret m			;a2a1
	inc (ix+000h)		;a2a2
	ret			;a2a5
sube_o_baja_2:
	ld a,(0e0d2h)		;a2a6   ; lo mas abajo que van los enemigos
	cp (ix+000h)		;a2a9
	ret p			;a2ac
	dec (ix+000h)		;a2ad
	ret			;a2b0
suelta_un_tesoro:
	push ix		;a2b1
	push bc			;a2b3
	ld ix,0e125h		;a2b4   ; las vasijas de la oleada, o los tesoros del mar
	ld iy,0e170h		;a2b8   ; como va cada vasija o tesoro
	ld de,00004h		;a2bc   ; cuatro bytes por sprite
	ld b,004h		;a2bf
busca_tesoro:
	ld a,(ix+000h)		;a2c1   ; linea
	cp 0cfh		;a2c4   ; CFh: no esta
	jr z,este_tesoro		;a2c6
	add ix,de		;a2c8
	inc iy		;a2ca
	djnz busca_tesoro		;a2cc
	jr fin_del_tesoro		;a2ce
este_tesoro:
	ld (ix+000h),h		;a2d0   ; linea
	ld (ix+001h),l		;a2d3   ; columna
	res 7,(ix+003h)		;a2d6   ; color
	call azar		;a2da   ; un numero de la lista del azar
	and 001h		;a2dd
	ld (iy+000h),a		;a2df   ; como va cada vasija o tesoro
fin_del_tesoro:
	pop bc			;a2e2
	pop ix		;a2e3
	ret			;a2e5
mueve_tesoros:
	ld iy,0e155h		;a2e6   ; la cuenta de los enemigos
	call cuenta_atras		;a2ea   ; una cuenta atras que se recarga sola
	ret nz			;a2ed
mueve_los_cuatro:
	ld ix,0e125h		;a2ee   ; las vasijas de la oleada, o los tesoros del mar
	ld iy,0e170h		;a2f2   ; como va cada vasija o tesoro
	ld b,004h		;a2f6
un_tesoro:
	ld a,(ix+000h)		;a2f8   ; linea
	cp 0cfh		;a2fb   ; CFh: no esta
	jr z,otro_tesoro		;a2fd
	call sube_y_baja		;a2ff   ; sube y baja mientras va
otro_tesoro:
	ld de,00004h		;a302   ; cuatro bytes por sprite
	add ix,de		;a305
	inc iy		;a307
	djnz un_tesoro		;a309
	ret			;a30b
explota:
	push ix		;a30c
	push iy		;a30e
	push bc			;a310
	ld ix,0e0f1h		;a311   ; las tres explosiones de los enemigos
	ld iy,0e075h		;a315   ; lo que dura cada explosion
	ld de,00004h		;a319   ; cuatro bytes por sprite
	ld b,003h		;a31c
busca_explosion:
	ld a,(iy+000h)		;a31e   ; lo que dura cada explosion
	cp 000h		;a321
	jr nz,otra_explosion		;a323
	ld (ix+000h),h		;a325   ; linea
	ld (ix+001h),l		;a328   ; columna
	ld (iy+000h),028h		;a32b   ; lo que dura cada explosion
	pop bc			;a32f
	pop iy		;a330
	pop ix		;a332
	ret			;a334
otra_explosion:
	add ix,de		;a335
	inc iy		;a337   ; cuatro bytes por sprite, y uno de cuenta
	djnz busca_explosion		;a339
	pop bc			;a33b
	pop iy		;a33c
	pop ix		;a33e
	ret			;a340
explota_pequeno:
	push ix		;a341
	push iy		;a343
	push bc			;a345
	ld ix,0e0fdh		;a346   ; las otras tres explosiones
	ld iy,0e078h		;a34a   ; lo que dura cada explosion de las otras
	ld de,00004h		;a34e   ; cuatro bytes por sprite
	ld b,003h		;a351
busca_explosion_2:
	ld a,(iy+000h)		;a353   ; lo que dura cada explosion de las otras
	cp 000h		;a356
	jr nz,otra_explosion_2		;a358
	ld (ix+000h),h		;a35a   ; linea
	ld (ix+001h),l		;a35d   ; columna
	ld (iy+000h),028h		;a360   ; lo que dura cada explosion de las otras
	pop bc			;a364
	pop iy		;a365
	pop ix		;a367
	ret			;a369
otra_explosion_2:
	add ix,de		;a36a
	inc iy		;a36c   ; cuatro bytes por sprite, y uno de cuenta
	djnz busca_explosion_2		;a36e
	pop bc			;a370
	pop iy		;a371
	pop ix		;a373
	ret			;a375
altura_al_azar:
	call azar		;a376   ; un numero de la lista del azar
	ld d,000h		;a379
	ld e,a			;a37b
	add hl,de			;a37c
	ld a,(hl)			;a37d
	ret			;a37e
aviso_de_la_fabrica:		; Por que puerta van a salir: la que esta mas lejos de ti
	ld a,(0e0e1h)		;a37f   ; el jugador: linea
	ld l,a			;a382
	ld e,06ch		;a383
	call compara		;a385   ; compara dos numeros
	ld a,040h		;a388
	jp m,pinta_el_aviso		;a38a
	ld a,030h		;a38d
pinta_el_aviso:
	ld (0e178h),a		;a38f   ; el color del aviso de la fabrica
	ld hl,028b8h		;a392   ; en los colores de los caracteres
	call para_escribir		;a395   ; direccion de la VRAM, para escribir
	ld b,020h		;a398
	call llena		;a39a   ; llena
	ret			;a39d
bota_en_el_vehiculo:
	ld ix,0e0e2h		;a39e   ; el jugador: columna
	ld bc,(0e0d5h)		;a3a2   ; entre que lineas esta el muelle
	ld a,(ix-001h)		;a3a6
	cp b			;a3a9
	ret m			;a3aa
	cp c			;a3ab
	ret p			;a3ac
	ld iy,0e146h		;a3ad   ; el vehiculo: cuatro sprites
	ld bc,0fe12h		;a3b1
	call entre_margenes		;a3b4   ; ¿esta entre los dos margenes?
	ret z			;a3b7
	ld a,000h		;a3b8
	ld (0e084h),a		;a3ba   ; por que paso va el retroceso; 18h, parado
	ld a,001h		;a3bd
	ld (0e06dh),a		;a3bf   ; lo que falta para el paso siguiente del retroceso
	ld a,(0e0d4h)		;a3c2   ; hacia donde bota el vehiculo
	ld (0e07dh),a		;a3c5   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
recarga_las_balas:		; Y gasta un salto
	ld hl,0e070h		;a3c8   ; cuanto le queda a la barra de saltos
	bit 7,(hl)		;a3cb   ; cuanto le queda a la barra de saltos
	ret nz			;a3cd
	call ruido_bote		;a3ce   ; el ruido del bote
	ld iy,0e06fh		;a3d1   ; cuanto le queda a la barra de saltos
	call cuenta_atras		;a3d5   ; una cuenta atras que se recarga sola
	ld a,(iy+000h)		;a3d8   ; cuanto le queda a la barra de saltos
	jr nz,quita_un_salto		;a3db
	ld (iy+001h),0ffh		;a3dd   ; cuanto le queda a la barra de saltos
	call ruido_ultimo_salto		;a3e1   ; el ruido del ultimo salto
	ld a,000h		;a3e4
quita_un_salto:
	ld hl,01aa2h		;a3e6   ; fila 21, columna 2
	ld d,000h		;a3e9
	ld e,a			;a3eb
	add hl,de			;a3ec
	call para_escribir		;a3ed   ; direccion de la VRAM, para escribir
	ld a,09fh		;a3f0
	out (098h),a		;a3f2   ; un byte a la VRAM
	ld iy,0e07fh		;a3f4   ; las balas: cuantas quedan
	ld (iy+000h),00ah		;a3f8   ; las balas: cuantas quedan
	ld (iy+001h),00ah		;a3fc   ; las balas: cuantas quedan
	ld (iy+002h),0a3h		;a400   ; las balas: con que caracter se pintan
	ld ix,0aff1h		;a404
	ld hl,002adh		;a408
	call dibuja		;a40b   ; un dibujo en la pantalla
	ld ix,0e08bh		;a40e   ; lo deprisa que va el vehiculo
	inc (ix+001h)		;a412   ; lo deprisa que va el vehiculo
	ld ix,0e034h		;a415   ; la cuenta del muelle
	ld (ix+000h),001h		;a419   ; la cuenta del muelle
	ld (ix+002h),001h		;a41d   ; el dibujo del muelle
	ret			;a421
mira_a_la_izquierda_tuya:
	push bc			;a422
	ld bc,000ffh		;a423
	call que_hay_ahi		;a426   ; que caracter hay ahi
	call se_puede_pisar		;a429   ; ¿se puede pisar?
	jr nz,mira_a_la_izquierda_fin		;a42c
	ld bc,008ffh		;a42e
	call que_hay_ahi		;a431   ; que caracter hay ahi
	call se_puede_pisar		;a434   ; ¿se puede pisar?
	jr nz,mira_a_la_izquierda_fin		;a437
	ld bc,00fffh		;a439
	call que_hay_ahi		;a43c   ; que caracter hay ahi
	call se_puede_pisar		;a43f   ; ¿se puede pisar?
mira_a_la_izquierda_fin:
	pop bc			;a442
	ret			;a443
pared_a_la_izquierda:
	push bc			;a444
	ld bc,000ffh		;a445
	call que_hay_ahi		;a448   ; que caracter hay ahi
	call es_pared		;a44b   ; ¿es pared?
	jr nz,pared_a_la_izquierda_fin		;a44e
	ld bc,008ffh		;a450
	call que_hay_ahi		;a453   ; que caracter hay ahi
	call es_pared		;a456   ; ¿es pared?
	jr nz,pared_a_la_izquierda_fin		;a459
	ld bc,00fffh		;a45b
	call que_hay_ahi		;a45e   ; que caracter hay ahi
	call es_pared		;a461   ; ¿es pared?
pared_a_la_izquierda_fin:
	pop bc			;a464
	ret			;a465
compara:
	ld h,000h		;a466
	ld d,h			;a468
	and a			;a469
	sbc hl,de		;a46a
	ret			;a46c
anda:		; Solo en el suelo
	ld a,(0e06eh)		;a46d   ; si esta en el suelo
	cp 000h		;a470
	ret z			;a472
	ld a,(0e071h)		;a473   ; lo que falta para poder disparar
	cp 002h		;a476
	ret p			;a478
	call palanca		;a479   ; la palanca
	cp 007h		;a47c
	jr z,anda_a_la_derecha		;a47e
	cp 00bh		;a480
	jr z,anda_a_la_izquierda		;a482
	ret			;a484
anda_a_la_derecha:
	ld ix,08f3bh		;a485   ; pasos a la derecha
	call mueve_las_piernas		;a489   ; mueve las piernas
	ret nz			;a48c
	ld b,004h		;a48d
un_paso_a_la_derecha:
	call mira_a_la_derecha		;a48f   ; ¿hay algo a la derecha?
	jr nz,mira_a_la_derecha_2		;a492
	inc (iy+001h)		;a494
	inc (iy+005h)		;a497
	djnz un_paso_a_la_derecha		;a49a
mira_a_la_derecha_2:
	ld a,020h		;a49c
	ld (0e07dh),a		;a49e   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	ret			;a4a1
anda_a_la_izquierda:
	ld ix,08f41h		;a4a2   ; pasos a la izquierda
	call mueve_las_piernas		;a4a6   ; mueve las piernas
	ret nz			;a4a9
	ld b,004h		;a4aa
un_paso_a_la_izquierda:
	call mira_a_la_izquierda_tuya		;a4ac   ; ¿hay algo a la izquierda?
	jr nz,mira_a_la_izquierda_2		;a4af
	dec (iy+001h)		;a4b1
	dec (iy+005h)		;a4b4
	djnz un_paso_a_la_izquierda		;a4b7
mira_a_la_izquierda_2:
	ld a,000h		;a4b9
	ld (0e07dh),a		;a4bb   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	ret			;a4be
coge_una_recarga:
	ld ix,0e0e1h		;a4bf   ; el jugador: linea
	ld iy,0e0e9h		;a4c3   ; las dos recargas, o el muelle
	ld bc,0fc0ch		;a4c7
	ld de,0f20eh		;a4ca
	ld a,002h		;a4cd
	call choca_con_alguno		;a4cf   ; ¿toca a alguno de estos?
	ret z			;a4d2
	ld (iy+000h),0cfh		;a4d3   ; lo quita
	call recarga_las_balas		;a4d7   ; bota y recarga
	ret			;a4da
hay_techo:
	push bc			;a4db
	ld bc,0ff02h		;a4dc
	call que_hay_ahi		;a4df   ; que caracter hay ahi
	cp 000h		;a4e2
	jr nz,hay_techo_fin		;a4e4
	ld bc,0ff08h		;a4e6
	call que_hay_ahi		;a4e9   ; que caracter hay ahi
	cp 000h		;a4ec
	jr nz,hay_techo_fin		;a4ee
	ld bc,0ff0dh		;a4f0
	call que_hay_ahi		;a4f3   ; que caracter hay ahi
	cp 000h		;a4f6
hay_techo_fin:
	pop bc			;a4f8
	ret			;a4f9
puntos_y_record:
	ld hl,(0e003h)		;a4fa   ; donde estan sus puntos
	ld de,00007h		;a4fd
	add hl,de			;a500
	ld de,0e1b0h		;a501   ; el record
	ld b,008h		;a504
compara_con_el_record:
	ld a,(de)			;a506
	cp (hl)			;a507
	jp m,nuevo_record		;a508
	jr nz,escribe_los_puntos		;a50b
	dec hl			;a50d
	dec de			;a50e
	djnz compara_con_el_record		;a50f   ; ocho cifras, de la mayor a la menor
nuevo_record:
	ld hl,(0e003h)		;a511   ; donde estan sus puntos
	ld de,0e1a9h		;a514   ; el record
	ld bc,00008h		;a517
	ldir		;a51a
escribe_los_puntos:
	ld hl,01ae5h		;a51c   ; fila 23, columna 5
	ld de,0e043h		;a51f   ; los puntos del jugador 1, una cifra por byte
	call seis_cifras		;a522   ; seis cifras
	ld hl,01af0h		;a525   ; fila 23, columna 16
	ld de,0e04bh		;a528   ; los puntos del jugador 2
	call seis_cifras		;a52b   ; seis cifras
	ld hl,01af8h		;a52e   ; fila 23, columna 24
	ld de,0e1adh		;a531   ; el record
	call seis_cifras		;a534   ; seis cifras
	ret			;a537
seis_cifras:
	call para_escribir		;a538   ; direccion de la VRAM, para escribir
	ld b,005h		;a53b
una_cifra_2:
	ld a,(de)			;a53d
	out (098h),a		;a53e   ; un byte a la VRAM
	dec de			;a540
	djnz una_cifra_2		;a541
	ld a,030h		;a543   ; el cero del final no cuenta: es fijo
	out (098h),a		;a545   ; un byte a la VRAM
	ret			;a547
mueve_las_piernas:
	ld iy,0e051h		;a548   ; la cuenta de los pasos
	call cuenta_atras		;a54c   ; una cuenta atras que se recarga sola
	ret nz			;a54f
	ld iy,0e085h		;a550   ; que paso de andar
	call cuenta_atras		;a554   ; una cuenta atras que se recarga sola
	ld iy,0e0e1h		;a557   ; el jugador: linea
	dec ix		;a55b
	ld d,000h		;a55d
	ld e,a			;a55f
	add ix,de		;a560
	ld a,(ix+000h)		;a562
	ld (iy+002h),a		;a565   ; dibujo
	add a,004h		;a568
	ld (iy+006h),a		;a56a   ; el otro sprite: dibujo
	push iy		;a56d
	call ruido_al_andar		;a56f
	pop iy		;a572
	xor a			;a574
	ret			;a575
bota_bajo_el_barco:
	ld ix,0e0e2h		;a576   ; el jugador: columna
	ld a,(ix-001h)		;a57a
	cp 018h		;a57d
	ret p			;a57f
	ld a,00ch		;a580
	ld (0e084h),a		;a582   ; por que paso va el retroceso; 18h, parado
	ld a,001h		;a585
	ld (0e06dh),a		;a587   ; lo que falta para el paso siguiente del retroceso
	ld a,060h		;a58a
	ld (0e07dh),a		;a58c   ; hacia donde disparo la ultima vez: 0, derecha; 20h, izquierda; 40h, abajo; 60h, arriba
	ret			;a58f
choca_con_alguno:		; A, cuantos; BC y DE, los margenes
	ld (0e179h),bc		;a590   ; el margen de alto del choque
	ld (0e17bh),de		;a594   ; el margen de ancho
	ld b,a			;a598
mira_ese:
	push bc			;a599
	ld a,(iy+000h)		;a59a
	cp 0cfh		;a59d   ; CFh: no esta
	jr z,mira_el_siguiente		;a59f
	bit 7,(iy+003h)		;a5a1
	jr nz,mira_el_siguiente		;a5a5
	ld bc,(0e179h)		;a5a7   ; el margen de alto del choque
	ld de,(0e17bh)		;a5ab   ; el margen de ancho
	call se_tocan		;a5af   ; ¿se tocan?
	jr z,mira_el_siguiente		;a5b2
	pop bc			;a5b4
	ret			;a5b5   ; Z a cero: lo toca
mira_el_siguiente:
	ld de,00004h		;a5b6   ; cuatro bytes por sprite
	add iy,de		;a5b9
	pop bc			;a5bb
	djnz mira_ese		;a5bc
	xor a			;a5be   ; no toca a nadie
	ret			;a5bf

; ----------------------------------------------------------------------
; ===== LOS RUIDOS =====
; ----------------------------------------------------------------------
musica_de_la_sala:
	ld iy,0e189h		;a5c0   ; voz C
	bit 7,(iy+000h)		;a5c4   ; la voz: si suena, y como
	ret z			;a5c8
	call mando_1		;a5c9   ; las luces del teclado o del joystick
	ld a,(0e07eh)		;a5cc   ; la sala: bit 7, dispersarse; 6, hay oleada; 0, de que lado
	bit 6,a		;a5cf
	jr z,sin_oleada		;a5d1
	ld hl,0ab87h		;a5d3   ; musica de la oleada
	ld de,0030dh		;a5d6
	jr empieza_la_musica		;a5d9
sin_oleada:
	ld hl,0ab70h		;a5db   ; musica de la sala 1
	ld de,0030dh		;a5de
	call azar		;a5e1   ; un numero de la lista del azar
	cp 003h		;a5e4
	jp p,empieza_la_musica		;a5e6
	ld hl,0ab77h		;a5e9   ; musica de la sala 2
	call mando_2		;a5ec   ; lo mismo, el otro
	ld de,0010dh		;a5ef
empieza_la_musica:
	ld (iy+000h),d		;a5f2   ; la voz: si suena, y como
	call empieza_sonido		;a5f5   ; empieza un sonido
	ld (iy+004h),e		;a5f8   ; la voz: el volumen
	ld iy,0e195h		;a5fb   ; el apagado de la voz C
	ld (iy+000h),001h		;a5ff   ; el apagado de la voz C
	ld (iy+001h),001h		;a603   ; el apagado de la voz C
	ld (iy+002h),001h		;a607   ; el apagado de la voz C
	ret			;a60b
ruido_ultima_bala:
	ld a,(0e198h)		;a60c   ; lo importante que es el ruido de la voz A
	cp 005h		;a60f   ; hay algo mas importante sonando
	ret p			;a611
	call calla_el_disparo		;a612   ; calla el disparo
	ld a,005h		;a615
	ld (0e198h),a		;a617   ; lo importante que es el ruido de la voz A
	ld iy,0e17dh		;a61a   ; voz A
	ld (iy+000h),004h		;a61e   ; la voz: si suena, y como
	ld hl,0ab92h		;a622   ; ruido sin balas
	call empieza_sonido		;a625   ; empieza un sonido
	ld (iy+004h),00eh		;a628   ; la voz: el volumen
	ret			;a62c
ruido_ultimo_salto:
	ld a,(0e198h)		;a62d   ; lo importante que es el ruido de la voz A
	cp 006h		;a630
	ret p			;a632
	call calla_el_disparo		;a633   ; calla el disparo
	ld a,005h		;a636
	ld (0e198h),a		;a638   ; lo importante que es el ruido de la voz A
	ld iy,0e17dh		;a63b   ; voz A
	ld (iy+000h),004h		;a63f   ; la voz: si suena, y como
	ld hl,0aba2h		;a643   ; ruido sin saltos
	call empieza_sonido		;a646   ; empieza un sonido
	ld (iy+004h),00eh		;a649   ; la voz: el volumen
	ret			;a64d
explosion_grave:
	ld bc,0061fh		;a64e
	ld de,00f04h		;a651
	jr explosion		;a654
explosion_aguda:
	ld bc,00612h		;a656
	ld de,00e03h		;a659
explosion:
	call registro_del_sonido		;a65c   ; un registro del sonido
	ld iy,0e189h		;a65f   ; voz C
	ld (iy+000h),001h		;a663   ; la voz: si suena, y como
	ld hl,0abc1h		;a667   ; ruido de explosion
	call empieza_sonido		;a66a   ; empieza un sonido
	ld (iy+004h),d		;a66d   ; la voz: el volumen
	ld iy,0e195h		;a670   ; el apagado de la voz C
	ld (iy+000h),001h		;a674   ; el apagado de la voz C
	ld (iy+001h),e		;a678   ; el apagado de la voz C
	ld (iy+002h),001h		;a67b   ; el apagado de la voz C
	ret			;a67f
ruido_al_salir_enemigo:
	ld a,001h		;a680
	ld (0e19bh),a		;a682   ; si suena algun motor
	ld a,(0e199h)		;a685   ; lo importante que es el de la voz B
	cp 003h		;a688
	ret p			;a68a
	ld a,002h		;a68b
	ld (0e199h),a		;a68d   ; lo importante que es el de la voz B
	ld iy,0e183h		;a690   ; voz B
	ld (iy+000h),001h		;a694   ; la voz: si suena, y como
	ld hl,0abc5h		;a698   ; ruido de enemigo
	call empieza_sonido		;a69b   ; empieza un sonido
	ld (iy+004h),00ch		;a69e   ; la voz: el volumen
	ld iy,0e192h		;a6a2   ; el apagado de la voz B
	ld (iy+000h),003h		;a6a6   ; el apagado de la voz B
	ld (iy+001h),003h		;a6aa   ; el apagado de la voz B
	ld (iy+002h),001h		;a6ae   ; el apagado de la voz B
	ret			;a6b2
motor_de_la_fabrica:
	ld a,(0e199h)		;a6b3   ; lo importante que es el de la voz B
	cp 001h		;a6b6
	ret p			;a6b8
	ld a,(0e19bh)		;a6b9   ; si suena algun motor
	cp 000h		;a6bc
	ret z			;a6be
	ld b,002h		;a6bf
	ld a,(0e1a6h)		;a6c1   ; el tono del motor de la fabrica
	ld c,a			;a6c4
	call registro_del_sonido		;a6c5   ; un registro del sonido
	ld bc,00301h		;a6c8
	call registro_del_sonido		;a6cb   ; un registro del sonido
	ld a,009h		;a6ce
	call lee_el_sonido		;a6d0   ; lee un registro del sonido
	cp 00ah		;a6d3
	jp m,sube_el_volumen		;a6d5
	ld b,07dh		;a6d8
	call azar		;a6da   ; un numero de la lista del azar
	bit 0,a		;a6dd
	jr z,otro_tono		;a6df
	ld b,01dh		;a6e1
otro_tono:
	ld a,b			;a6e3
	ld (0e1a6h),a		;a6e4   ; el tono del motor de la fabrica
	ld a,000h		;a6e7
sube_el_volumen:
	inc a			;a6e9
	ld b,009h		;a6ea
	ld c,a			;a6ec
	call registro_del_sonido		;a6ed   ; un registro del sonido
	ret			;a6f0
motor_del_helicoptero:
	ld a,(0e199h)		;a6f1   ; lo importante que es el de la voz B
	cp 001h		;a6f4
	ret p			;a6f6
	ld a,(0e19bh)		;a6f7   ; si suena algun motor
	cp 000h		;a6fa
	ret z			;a6fc
	ld bc,00270h		;a6fd
	call registro_del_sonido		;a700   ; un registro del sonido
	ld bc,00302h		;a703
	call registro_del_sonido		;a706   ; un registro del sonido
	ld a,009h		;a709
	call lee_el_sonido		;a70b   ; lee un registro del sonido
	cp 00ah		;a70e
	jp m,sube_de_tres_en_tres		;a710
	ld a,000h		;a713
sube_de_tres_en_tres:
	inc a			;a715
	inc a			;a716
	inc a			;a717
	ld b,009h		;a718
	ld c,a			;a71a
	call registro_del_sonido		;a71b   ; un registro del sonido
	ret			;a71e
ruido_bomba_del_mar:
	ld a,(0e199h)		;a71f   ; lo importante que es el de la voz B
	cp 002h		;a722
	ret p			;a724
	ld a,001h		;a725
	ld (0e199h),a		;a727   ; lo importante que es el de la voz B
	ld iy,0e183h		;a72a   ; voz B
	ld (iy+000h),001h		;a72e   ; la voz: si suena, y como
	ld hl,0abd8h		;a732   ; ruido en el mar
	call empieza_sonido		;a735   ; empieza un sonido
	ld (iy+004h),00eh		;a738   ; la voz: el volumen
	ld iy,0e192h		;a73c   ; el apagado de la voz B
	ld (iy+000h),001h		;a740   ; el apagado de la voz B
	ld (iy+001h),002h		;a744   ; el apagado de la voz B
	ld (iy+002h),001h		;a748   ; el apagado de la voz B
	ret			;a74c
ruido_oleada:
	ld a,006h		;a74d
	ld (0e199h),a		;a74f   ; lo importante que es el de la voz B
	ld hl,0abe5h		;a752   ; musica empieza oleada
	ld iy,0e183h		;a755   ; voz B
	ld (iy+000h),001h		;a759   ; la voz: si suena, y como
	call empieza_sonido		;a75d   ; empieza un sonido
	ld (iy+004h),00eh		;a760   ; la voz: el volumen
	ld iy,0e192h		;a764   ; el apagado de la voz B
	ld (iy+000h),001h		;a768   ; el apagado de la voz B
	ld (iy+001h),001h		;a76c   ; el apagado de la voz B
	ld (iy+002h),001h		;a770   ; el apagado de la voz B
	ret			;a774
ruido_vasija:
	ld a,(0e199h)		;a775   ; lo importante que es el de la voz B
	cp 006h		;a778
	ret p			;a77a
	ld a,005h		;a77b
	ld (0e198h),a		;a77d   ; lo importante que es el ruido de la voz A
	ld (0e199h),a		;a780   ; lo importante que es el de la voz B
	ld hl,0abfeh		;a783   ; musica vasija a
	ld de,0ac33h		;a786   ; musica vasija b
	ld iy,0e17dh		;a789   ; voz A
	ld (iy+000h),002h		;a78d   ; la voz: si suena, y como
	call empieza_sonido		;a791   ; empieza un sonido
	ex de,hl			;a794
	ld iy,0e183h		;a795   ; voz B
	ld (iy+000h),002h		;a799   ; la voz: si suena, y como
	call empieza_sonido		;a79d   ; empieza un sonido
	ret			;a7a0
ruido_enemigo_de_la_sala:
	ld a,(0e199h)		;a7a1   ; lo importante que es el de la voz B
	cp 006h		;a7a4
	ret p			;a7a6
	ld a,005h		;a7a7
	ld (0e198h),a		;a7a9   ; lo importante que es el ruido de la voz A
	ld (0e199h),a		;a7ac   ; lo importante que es el de la voz B
	ld hl,0ac68h		;a7af   ; musica enemigo a1
	ld de,0ac9dh		;a7b2   ; musica enemigo b1
	call azar		;a7b5   ; un numero de la lista del azar
	bit 0,a		;a7b8
	jr nz,a_dos_voces		;a7ba
	ld hl,0acd2h		;a7bc   ; musica enemigo a2
	ld de,0ad07h		;a7bf   ; musica enemigo b2
a_dos_voces:
	ld iy,0e17dh		;a7c2   ; voz A
	ld (iy+000h),002h		;a7c6   ; la voz: si suena, y como
	call empieza_sonido		;a7ca   ; empieza un sonido
	ex de,hl			;a7cd
	ld iy,0e183h		;a7ce   ; voz B
	ld (iy+000h),002h		;a7d2   ; la voz: si suena, y como
	call empieza_sonido		;a7d6   ; empieza un sonido
	ret			;a7d9
ruido_misil:
	ld a,(0e199h)		;a7da   ; lo importante que es el de la voz B
	cp 003h		;a7dd
	ret p			;a7df
	ld a,001h		;a7e0
	ld (0e1a0h),a		;a7e2   ; si suena una bomba
	ld (0e19eh),a		;a7e5   ; la cuenta de la bomba que cae
	inc a			;a7e8
	ld (0e199h),a		;a7e9   ; lo importante que es el de la voz B
	ld bc,002e0h		;a7ec
	call registro_del_sonido		;a7ef   ; un registro del sonido
	ld bc,00300h		;a7f2
	call registro_del_sonido		;a7f5   ; un registro del sonido
	ld bc,0090ch		;a7f8
	call registro_del_sonido		;a7fb   ; un registro del sonido
	ret			;a7fe
misil_que_cae:
	ld a,(0e1a0h)		;a7ff   ; si suena una bomba
	cp 000h		;a802
	ret z			;a804
	ld iy,0e19eh		;a805   ; la cuenta de la bomba que cae
	call cuenta_atras		;a809   ; una cuenta atras que se recarga sola
	jr nz,cada_vez_mas_agudo		;a80c
	ld a,009h		;a80e
	ld b,a			;a810
	call lee_el_sonido		;a811   ; lee un registro del sonido
	dec a			;a814
	ld c,a			;a815
	call registro_del_sonido		;a816   ; un registro del sonido
cada_vez_mas_agudo:
	ld a,002h		;a819
	call lee_el_sonido		;a81b   ; lee un registro del sonido
	ld h,000h		;a81e
	ld l,a			;a820
	ld b,a			;a821
	ld d,h			;a822
	ld e,04fh		;a823
	and a			;a825
	sbc hl,de		;a826
	jp m,acaba_el_misil		;a828
	ld a,b			;a82b
	sub 004h		;a82c
	ld b,002h		;a82e
	ld c,a			;a830
	call registro_del_sonido		;a831   ; un registro del sonido
	ret			;a834
acaba_el_misil:
	call calla_el_misil		;a835   ; calla la bomba
	ret			;a838
calla_el_misil:
	ld a,000h		;a839
	ld (0e1a0h),a		;a83b   ; si suena una bomba
	ld bc,00900h		;a83e
	call registro_del_sonido		;a841   ; un registro del sonido
	ld a,(0e199h)		;a844   ; lo importante que es el de la voz B
	cp 002h		;a847
	ret nz			;a849
	ld a,000h		;a84a
	ld (0e199h),a		;a84c   ; lo importante que es el de la voz B
	ret			;a84f
calla_el_motor:
	ld a,000h		;a850
	ld (0e19bh),a		;a852   ; si suena algun motor
	ld bc,00900h		;a855
	call registro_del_sonido		;a858   ; un registro del sonido
	ld a,(0e199h)		;a85b   ; lo importante que es el de la voz B
	cp 001h		;a85e
	ret nz			;a860
	ld a,000h		;a861
	ld (0e199h),a		;a863   ; lo importante que es el de la voz B
	ret			;a866
ruido_pulpo:
	ld a,(0e199h)		;a867   ; lo importante que es el de la voz B
	cp 003h		;a86a
	ret p			;a86c
	ld a,002h		;a86d
	ld (0e199h),a		;a86f   ; lo importante que es el de la voz B
	ld iy,0e183h		;a872   ; voz B
	ld (iy+000h),001h		;a876   ; la voz: si suena, y como
	ld hl,0ad3ch		;a87a   ; ruido de pulpo
	call empieza_sonido		;a87d   ; empieza un sonido
	ld (iy+004h),00eh		;a880   ; la voz: el volumen
	ld iy,0e192h		;a884   ; el apagado de la voz B
	ld (iy+000h),001h		;a888   ; el apagado de la voz B
	ld (iy+001h),002h		;a88c   ; el apagado de la voz B
	ld (iy+002h),001h		;a890   ; el apagado de la voz B
	ret			;a894
ruido_tesoro:
	ld a,(0e19ah)		;a895   ; lo importante que es el de la voz C
	cp 004h		;a898
	ret p			;a89a
	ld a,003h		;a89b
	ld (0e19ah),a		;a89d   ; lo importante que es el de la voz C
	ld iy,0e189h		;a8a0   ; voz C
	ld (iy+000h),004h		;a8a4   ; la voz: si suena, y como
	ld hl,0ad49h		;a8a8   ; ruido de tesoro
	call empieza_sonido		;a8ab   ; empieza un sonido
	ld (iy+004h),00ch		;a8ae   ; la voz: el volumen
	ret			;a8b2
ruido_bote:
	ld a,(0e198h)		;a8b3   ; lo importante que es el ruido de la voz A
	cp 005h		;a8b6
	ret p			;a8b8
	call calla_el_disparo		;a8b9   ; calla el disparo
	ld a,004h		;a8bc
	ld (0e198h),a		;a8be   ; lo importante que es el ruido de la voz A
	ld iy,0e17dh		;a8c1   ; voz A
	ld (iy+000h),004h		;a8c5   ; la voz: si suena, y como
	ld hl,0ad5fh		;a8c9   ; ruido de bote
	call empieza_sonido		;a8cc   ; empieza un sonido
	ld (iy+004h),00ch		;a8cf   ; la voz: el volumen
	ret			;a8d3
burbujas:
	ld a,(0e198h)		;a8d4   ; lo importante que es el ruido de la voz A
	cp 001h		;a8d7
	ret p			;a8d9
	ld b,000h		;a8da
	ld hl,0ad6bh		;a8dc   ; tonos de burbujas
	ld a,(0e1a7h)		;a8df   ; la cuenta de las burbujas
	ld d,b			;a8e2
	ld e,a			;a8e3
	add hl,de			;a8e4
	ld c,(hl)			;a8e5
	call registro_del_sonido		;a8e6   ; un registro del sonido
	ld bc,00100h		;a8e9
	call registro_del_sonido		;a8ec   ; un registro del sonido
	ld a,008h		;a8ef
	call lee_el_sonido		;a8f1   ; lee un registro del sonido
	cp 00ah		;a8f4
	jp m,suben_de_volumen		;a8f6
	ld iy,0e1a7h		;a8f9   ; la cuenta de las burbujas
	call cuenta_atras		;a8fd   ; una cuenta atras que se recarga sola
	ld a,000h		;a900
suben_de_volumen:
	inc a			;a902
	ld b,008h		;a903
	ld c,a			;a905
	call registro_del_sonido		;a906   ; un registro del sonido
	ret			;a909
ruido_disparo:
	ld a,(0e198h)		;a90a   ; lo importante que es el ruido de la voz A
	cp 004h		;a90d
	ret p			;a90f
	ld a,001h		;a910
	ld (0e1a5h),a		;a912   ; si suena un disparo
	ld (0e1a3h),a		;a915   ; la cuenta del disparo
	ld a,003h		;a918
	ld (0e198h),a		;a91a   ; lo importante que es el ruido de la voz A
	ld a,0feh		;a91d
	ld (0e17dh),a		;a91f   ; voz A
	ld bc,00010h		;a922
	call registro_del_sonido		;a925   ; un registro del sonido
	ld bc,00100h		;a928
	call registro_del_sonido		;a92b   ; un registro del sonido
	ld bc,0080dh		;a92e
	call registro_del_sonido		;a931   ; un registro del sonido
	ret			;a934
sigue_el_disparo:
	ld a,(0e1a5h)		;a935   ; si suena un disparo
	cp 000h		;a938
	ret z			;a93a
	ld iy,0e1a3h		;a93b   ; la cuenta del disparo
	call cuenta_atras		;a93f   ; una cuenta atras que se recarga sola
	jr nz,cada_vez_mas_grave		;a942
	ld a,008h		;a944
	ld b,a			;a946
	call lee_el_sonido		;a947   ; lee un registro del sonido
	dec a			;a94a
	ld c,a			;a94b
	call registro_del_sonido		;a94c   ; un registro del sonido
cada_vez_mas_grave:
	ld a,000h		;a94f
	call lee_el_sonido		;a951   ; lee un registro del sonido
	ld h,000h		;a954
	ld l,a			;a956
	ld b,a			;a957
	ld d,h			;a958
	ld e,0f0h		;a959
	and a			;a95b
	sbc hl,de		;a95c
	jp p,acaba_el_disparo		;a95e
	ld a,00ch		;a961
	add a,b			;a963
	ld b,000h		;a964
	ld c,a			;a966
	call registro_del_sonido		;a967   ; un registro del sonido
	ret			;a96a
acaba_el_disparo:
	call calla_el_disparo		;a96b   ; calla el disparo
	ret			;a96e
calla_el_disparo:
	ld a,000h		;a96f
	ld (0e1a5h),a		;a971   ; si suena un disparo
	ld bc,00800h		;a974
	call registro_del_sonido		;a977   ; un registro del sonido
	ld a,(0e198h)		;a97a   ; lo importante que es el ruido de la voz A
	cp 003h		;a97d
	ret nz			;a97f
	ld a,000h		;a980
	ld (0e198h),a		;a982   ; lo importante que es el ruido de la voz A
	ret			;a985
musica_de_morir:
	call calla_el_disparo		;a986   ; calla el disparo
	call calla_el_misil		;a989   ; calla la bomba
	ld a,009h		;a98c
	ld (0e198h),a		;a98e   ; lo importante que es el ruido de la voz A
	ld (0e199h),a		;a991   ; lo importante que es el de la voz B
	ld iy,0e17dh		;a994   ; voz A
	ld (iy+000h),004h		;a998   ; la voz: si suena, y como
	ld hl,0ad71h		;a99c   ; musica muerte a
	call empieza_sonido		;a99f   ; empieza un sonido
	ld (iy+004h),00dh		;a9a2   ; la voz: el volumen
	ld iy,0e183h		;a9a6   ; voz B
	ld (iy+000h),004h		;a9aa   ; la voz: si suena, y como
	ld hl,0ad7eh		;a9ae   ; musica muerte b
	call empieza_sonido		;a9b1   ; empieza un sonido
	ld (iy+004h),00eh		;a9b4   ; la voz: el volumen
	ret			;a9b8
musica_del_letrero:
	ld a,009h		;a9b9
	ld (0e198h),a		;a9bb   ; lo importante que es el ruido de la voz A
	ld (0e199h),a		;a9be   ; lo importante que es el de la voz B
	ld iy,0e17dh		;a9c1   ; voz A
	ld (iy+000h),004h		;a9c5   ; la voz: si suena, y como
	ld hl,0ad8fh		;a9c9   ; musica letrero a
	call empieza_sonido		;a9cc   ; empieza un sonido
	ld (iy+004h),00bh		;a9cf   ; la voz: el volumen
	ld iy,0e183h		;a9d3   ; voz B
	ld (iy+000h),001h		;a9d7   ; la voz: si suena, y como
	ld hl,0ada8h		;a9db   ; musica letrero b
	call empieza_sonido		;a9de   ; empieza un sonido
	ld (iy+004h),00eh		;a9e1   ; la voz: el volumen
	ld iy,0e192h		;a9e5   ; el apagado de la voz B
	ld (iy+000h),001h		;a9e9   ; el apagado de la voz B
	ld (iy+001h),002h		;a9ed   ; el apagado de la voz B
	ld (iy+002h),001h		;a9f1   ; el apagado de la voz B
	ret			;a9f5
ruido_al_andar:
	ld a,(0e198h)		;a9f6   ; lo importante que es el ruido de la voz A
	cp 002h		;a9f9
	ret p			;a9fb
	ld a,002h		;a9fc
	ld (0e198h),a		;a9fe   ; lo importante que es el ruido de la voz A
	ld iy,0e17dh		;aa01   ; voz A
	ld (iy+000h),001h		;aa05   ; la voz: si suena, y como
	ld hl,0adcah		;aa09   ; ruido de paso
	call empieza_sonido		;aa0c   ; empieza un sonido
	ld (iy+004h),00eh		;aa0f   ; la voz: el volumen
	ld iy,0e18fh		;aa13   ; el apagado de la voz A
	ld (iy+000h),001h		;aa17   ; el apagado de la voz A
	ld (iy+001h),001h		;aa1b   ; el apagado de la voz A
	ld (iy+002h),002h		;aa1f   ; el apagado de la voz A
	ret			;aa23
ruido_del_aire:
	ld a,(0e198h)		;aa24   ; lo importante que es el ruido de la voz A
	cp 001h		;aa27
	ret p			;aa29
	ld a,001h		;aa2a
	ld (0e198h),a		;aa2c   ; lo importante que es el ruido de la voz A
	ld iy,0e17dh		;aa2f   ; voz A
	ld (iy+000h),001h		;aa33   ; la voz: si suena, y como
	ld hl,0add1h		;aa37   ; ruido del helicoptero
	call empieza_sonido		;aa3a   ; empieza un sonido
	ld (iy+004h),00ah		;aa3d   ; la voz: el volumen
	ld iy,0e18fh		;aa41   ; el apagado de la voz A
	ld (iy+000h),001h		;aa45   ; el apagado de la voz A
	ld (iy+001h),003h		;aa49   ; el apagado de la voz A
	ld (iy+002h),001h		;aa4d   ; el apagado de la voz A
	ret			;aa51
ruido_disparo_en_el_agua:
	ld a,(0e198h)		;aa52   ; lo importante que es el ruido de la voz A
	cp 003h		;aa55
	ret p			;aa57
	ld a,002h		;aa58
	ld (0e198h),a		;aa5a   ; lo importante que es el ruido de la voz A
	ld iy,0e17dh		;aa5d   ; voz A
	ld (iy+000h),001h		;aa61   ; la voz: si suena, y como
	ld hl,0addbh		;aa65   ; ruido de disparo en el mar
	call empieza_sonido		;aa68   ; empieza un sonido
	ld (iy+004h),00eh		;aa6b   ; la voz: el volumen
	ld iy,0e18fh		;aa6f   ; el apagado de la voz A
	ld (iy+000h),001h		;aa73   ; el apagado de la voz A
	ld (iy+001h),001h		;aa77   ; el apagado de la voz A
	ld (iy+002h),001h		;aa7b   ; el apagado de la voz A
	ret			;aa7f
toca_voz_a:
	ld iy,0e17dh		;aa80   ; voz A
	ld de,00800h		;aa84
	call toca		;aa87   ; un paso de esta voz
	ret			;aa8a
toca_voz_b:
	ld iy,0e183h		;aa8b   ; voz B
	ld de,00902h		;aa8f
	call toca		;aa92   ; un paso de esta voz
	ret			;aa95
toca_voz_c:
	ld iy,0e189h		;aa96   ; voz C
	ld de,00a04h		;aa9a
	call toca		;aa9d   ; un paso de esta voz
	ret			;aaa0
toca:		; D, el registro del volumen; E, el del tono
	bit 7,(iy+000h)		;aaa1   ; callada
	ret nz			;aaa5
	ld a,(iy+001h)		;aaa6   ; la voz: lo que queda de nota
	dec a			;aaa9
	ld (iy+001h),a		;aaaa   ; la voz: lo que queda de nota
	cp 002h		;aaad   ; las dos ultimas, sin sonido
	ret p			;aaaf
	cp 000h		;aab0
	jr z,nota_siguiente		;aab2
	ld a,(iy+000h)		;aab4   ; la voz: si suena, y como
	cp 001h		;aab7
	ret z			;aab9
	ld b,d			;aaba
	ld c,000h		;aabb
	call registro_del_sonido		;aabd   ; un registro del sonido
	ret			;aac0
nota_siguiente:
	ld c,(iy+002h)		;aac1   ; la voz: por donde va
	ld b,(iy+003h)		;aac4   ; la voz: por donde va
	push bc			;aac7
	pop ix		;aac8
	push bc			;aaca
	pop hl			;aacb
	ld a,(hl)			;aacc
	cp 0ffh		;aacd
	jr nz,pone_la_nota		;aacf
	ld (iy+000h),0feh		;aad1   ; la voz: si suena, y como
	ld b,d			;aad5
	ld c,000h		;aad6
	call registro_del_sonido		;aad8   ; un registro del sonido
	ld hl,0e198h		;aadb   ; lo importante que es el ruido de la voz A
	srl e		;aade
	ld d,000h		;aae0
	add hl,de			;aae2
	ld (hl),000h		;aae3   ; lo importante que es el ruido de la voz A
	ret			;aae5
pone_la_nota:
	ld a,(iy+000h)		;aae6   ; la voz: si suena, y como
	cp 003h		;aae9
	jr z,pone_el_volumen		;aaeb
	ld c,(ix+001h)		;aaed
	ld b,e			;aaf0
	call registro_del_sonido		;aaf1   ; un registro del sonido
	inc ix		;aaf4
	ld c,(ix+001h)		;aaf6
	inc e			;aaf9
	ld b,e			;aafa
	call registro_del_sonido		;aafb   ; un registro del sonido
	inc ix		;aafe
pone_el_volumen:
	ld b,d			;ab00
	ld c,(iy+004h)		;ab01   ; la voz: el volumen
	ld (iy+005h),c		;ab04   ; la voz: el volumen de ahora
	ld a,(iy+000h)		;ab07   ; la voz: si suena, y como
	cp 002h		;ab0a
	jr nz,y_por_donde_va		;ab0c
	ld c,(ix+001h)		;ab0e
	inc ix		;ab11
y_por_donde_va:
	call registro_del_sonido		;ab13   ; un registro del sonido
	ld a,(hl)			;ab16
	ld (iy+001h),a		;ab17
	inc ix		;ab1a
	push ix		;ab1c
	pop bc			;ab1e
	ld (iy+002h),c		;ab1f
	ld (iy+003h),b		;ab22
	ret			;ab25
apaga_las_notas:
	ld ix,0e17dh		;ab26   ; voz A
	ld iy,0e18fh		;ab2a   ; el apagado de la voz A
	ld de,00006h		;ab2e
	ld h,008h		;ab31
una_voz:
	bit 0,(ix+000h)		;ab33   ; la voz: si suena, y como
	jr z,la_otra_voz		;ab37
	ld a,(ix+005h)		;ab39   ; la voz: el volumen de ahora
	cp 000h		;ab3c
	jr z,la_otra_voz		;ab3e
	call cuenta_atras		;ab40   ; una cuenta atras que se recarga sola
	jr nz,la_otra_voz		;ab43
	ld b,(iy+002h)		;ab45   ; el apagado de la voz A
baja_el_volumen:
	dec (ix+005h)		;ab48   ; la voz: el volumen de ahora
	jr z,lo_escribe		;ab4b
	djnz baja_el_volumen		;ab4d
lo_escribe:
	ld b,h			;ab4f
	ld c,(ix+005h)		;ab50   ; la voz: el volumen de ahora
	call registro_del_sonido		;ab53   ; un registro del sonido
la_otra_voz:
	add ix,de		;ab56
	inc iy		;ab58   ; tres bytes de apagado por voz
	inc iy		;ab5a
	inc iy		;ab5c
	inc h			;ab5e
	ld a,h			;ab5f
	cp 00bh		;ab60
	jr nz,una_voz		;ab62
	ret			;ab64
empieza_sonido:
	ld (iy+001h),001h		;ab65   ; el apagado de la voz A
	ld (iy+002h),l		;ab69   ; el apagado de la voz A
	ld (iy+003h),h		;ab6c   ; el apagado de la voz B
	ret			;ab6f

; ----------------------------------------------------------------------
; DATOS musica_de_la_sala_1: Voz C, a veces
;   0xab70..0xab77  (7 bytes)
DATA_musica_de_la_sala_1:
	defb 00ch,006h,006h,006h,006h,00ch,0ffh	; ab70

; ----------------------------------------------------------------------
; DATOS musica_de_la_sala_2: Voz C, las demas
;   0xab77..0xab87  (16 bytes)
DATA_musica_de_la_sala_2:
	defb 00ch,080h,002h,006h,000h,002h,006h,000h,002h,00ch,080h,002h,00ch,000h,002h,0ffh	; ab77  ................

; ----------------------------------------------------------------------
; DATOS musica_de_la_oleada: Voz C, mientras hay oleada
;   0xab87..0xab92  (11 bytes)
DATA_musica_de_la_oleada:
	defb 006h,003h,003h,006h,003h,003h,006h,006h,006h,006h,0ffh	; ab87  ...........

; ----------------------------------------------------------------------
; DATOS ruido_sin_balas: Se ha gastado la ultima
;   0xab92..0xaba2  (16 bytes)
DATA_ruido_sin_balas:
	defb 010h,010h,001h,010h,010h,001h,010h,010h,001h,010h,010h,001h,010h,010h,001h,0ffh	; ab92  ................

; ----------------------------------------------------------------------
; DATOS ruido_sin_saltos: Se ha gastado la barra de saltos
;   0xaba2..0xabc1  (31 bytes)
DATA_ruido_sin_saltos:
	defb 008h,050h,000h,008h,050h,000h,008h,050h,000h,008h,050h,000h,008h,050h,000h,008h	; aba2  .P..P..P..P..P..
	defb 050h,000h,008h,050h,000h,008h,050h,000h,008h,050h,000h,008h,050h,000h,0ffh	; abb2  P..P..P..P..P..

; ----------------------------------------------------------------------
; DATOS ruido_de_explosion: Una nota
;   0xabc1..0xabc5  (4 bytes)
DATA_ruido_de_explosion:
	defb 050h,000h,000h,0ffh	; abc1

; ----------------------------------------------------------------------
; DATOS ruido_de_enemigo: Sale un enemigo en la fabrica
;   0xabc5..0xabd8  (19 bytes)
DATA_ruido_de_enemigo:
	defb 004h,035h,000h,004h,015h,000h,008h,024h,000h,004h,030h,000h,008h,028h,000h,004h	; abc5  .5.....$..0..(..
	defb 010h,000h,0ffh	; abd5

; ----------------------------------------------------------------------
; DATOS ruido_en_el_mar: Bomba destruida
;   0xabd8..0xabe5  (13 bytes)
DATA_ruido_en_el_mar:
	defb 00ah,035h,000h,008h,024h,000h,006h,01bh,000h,006h,012h,000h,0ffh	; abd8  .5..$........

; ----------------------------------------------------------------------
; DATOS musica_empieza_oleada: Llega la oleada
;   0xabe5..0xabfe  (25 bytes)
DATA_musica_empieza_oleada:
	defb 005h,01bh,000h,005h,01bh,000h,005h,01bh,000h,005h,01bh,000h,005h,01bh,000h,005h	; abe5  ................
	defb 01bh,000h,005h,01bh,000h,005h,01bh,000h,0ffh	; abf5  .........

; ----------------------------------------------------------------------
; DATOS musica_vasija_a: Al darle a una vasija, la primera voz
;   0xabfe..0xac33  (53 bytes)
DATA_musica_vasija_a:
	defb 004h,055h,000h,00bh,004h,06bh,000h,00dh,004h,055h,000h,00dh,004h,06bh,000h,00bh	; abfe  .U...k...U...k..
	defb 004h,055h,000h,009h,004h,06bh,000h,00bh,004h,055h,000h,00dh,004h,06bh,000h,00bh	; ac0e  .U...k...U...k..
	defb 004h,055h,000h,009h,004h,055h,000h,007h,004h,06bh,000h,009h,004h,055h,000h,007h	; ac1e  .U...U...k...U..
	defb 004h,06bh,000h,005h,0ffh	; ac2e

; ----------------------------------------------------------------------
; DATOS musica_vasija_b: La segunda
;   0xac33..0xac68  (53 bytes)
DATA_musica_vasija_b:
	defb 004h,024h,000h,00bh,004h,024h,000h,00dh,004h,024h,000h,00dh,004h,024h,000h,00bh	; ac33  .$...$...$...$..
	defb 004h,024h,000h,009h,004h,024h,000h,00bh,004h,024h,000h,00dh,004h,024h,000h,00bh	; ac43  .$...$...$...$..
	defb 004h,024h,000h,009h,004h,024h,000h,007h,004h,024h,000h,009h,004h,024h,000h,007h	; ac53  .$...$...$...$..
	defb 004h,024h,000h,005h,0ffh	; ac63

; ----------------------------------------------------------------------
; DATOS musica_enemigo_a1: Al darle a un rombo de la sala
;   0xac68..0xac9d  (53 bytes)
DATA_musica_enemigo_a1:
	defb 004h,050h,000h,00bh,004h,07fh,000h,00dh,004h,050h,000h,00dh,004h,07fh,000h,00bh	; ac68  .P.......P......
	defb 004h,050h,000h,009h,004h,07fh,000h,00bh,004h,050h,000h,00dh,004h,07fh,000h,00bh	; ac78  .P.......P......
	defb 004h,050h,000h,009h,004h,050h,000h,007h,004h,07fh,000h,009h,004h,050h,000h,007h	; ac88  .P...P.......P..
	defb 004h,07fh,000h,005h,0ffh	; ac98

; ----------------------------------------------------------------------
; DATOS musica_enemigo_b1: La segunda voz
;   0xac9d..0xacd2  (53 bytes)
DATA_musica_enemigo_b1:
	defb 004h,0beh,000h,00bh,004h,0beh,000h,00dh,004h,0beh,000h,00dh,004h,0beh,000h,00bh	; ac9d  ................
	defb 004h,0beh,000h,009h,004h,0beh,000h,00bh,004h,0beh,000h,00dh,004h,0beh,000h,00bh	; acad  ................
	defb 004h,0beh,000h,009h,004h,0beh,000h,007h,004h,0beh,000h,009h,004h,0beh,000h,007h	; acbd  ................
	defb 004h,0beh,000h,005h,0ffh	; accd

; ----------------------------------------------------------------------
; DATOS musica_enemigo_a2: Otra que le puede tocar
;   0xacd2..0xad07  (53 bytes)
DATA_musica_enemigo_a2:
	defb 004h,0aah,000h,00bh,004h,0d6h,000h,00dh,004h,0aah,000h,00dh,004h,0d6h,000h,00bh	; acd2  ................
	defb 004h,0aah,000h,009h,004h,0d6h,000h,00bh,004h,0aah,000h,00dh,004h,0d6h,000h,00bh	; ace2  ................
	defb 004h,0aah,000h,009h,004h,0aah,000h,007h,004h,0d6h,000h,009h,004h,0aah,000h,007h	; acf2  ................
	defb 004h,0d6h,000h,005h,0ffh	; ad02

; ----------------------------------------------------------------------
; DATOS musica_enemigo_b2: La segunda voz
;   0xad07..0xad3c  (53 bytes)
DATA_musica_enemigo_b2:
	defb 004h,047h,000h,00bh,004h,047h,000h,00dh,004h,047h,000h,00dh,004h,047h,000h,00bh	; ad07  .G...G...G...G..
	defb 004h,047h,000h,009h,004h,047h,000h,00bh,004h,047h,000h,00dh,004h,047h,000h,00bh	; ad17  .G...G...G...G..
	defb 004h,047h,000h,009h,004h,047h,000h,007h,004h,047h,000h,009h,004h,047h,000h,007h	; ad27  .G...G...G...G..
	defb 004h,047h,000h,005h,0ffh	; ad37

; ----------------------------------------------------------------------
; DATOS ruido_de_pulpo: Al darle a un pulpo
;   0xad3c..0xad49  (13 bytes)
DATA_ruido_de_pulpo:
	defb 00ah,07dh,001h,008h,0d6h,000h,006h,01dh,001h,006h,0aah,000h,0ffh	; ad3c  .}...........

; ----------------------------------------------------------------------
; DATOS ruido_de_tesoro: Al coger un tesoro
;   0xad49..0xad5f  (22 bytes)
DATA_ruido_de_tesoro:
	defb 004h,0a0h,000h,004h,0beh,000h,004h,0a0h,000h,008h,0d6h,000h,008h,0aah,000h,008h	; ad49  ................
	defb 0beh,000h,004h,0d6h,000h,0ffh	; ad59

; ----------------------------------------------------------------------
; DATOS ruido_de_bote: Al botar en el vehiculo
;   0xad5f..0xad6b  (12 bytes)
DATA_ruido_de_bote:
	defb 008h,090h,001h,004h,040h,001h,008h,010h,001h,004h,080h,000h	; ad5f  ....@.......

; ----------------------------------------------------------------------
; DATOS tonos_de_burbujas: Las burbujas del mar
;   0xad6b..0xad71  (6 bytes)
DATA_tonos_de_burbujas:
	defb 0ffh,0beh,06bh,08fh,055h,0a0h	; ad6b

; ----------------------------------------------------------------------
; DATOS musica_muerte_a: La primera voz
;   0xad71..0xad7e  (13 bytes)
DATA_musica_muerte_a:
	defb 010h,0d6h,000h,010h,01dh,001h,010h,053h,001h,020h,0ach,001h,0ffh	; ad71  .......S. ...

; ----------------------------------------------------------------------
; DATOS musica_muerte_b: La segunda
;   0xad7e..0xad8f  (17 bytes)
DATA_musica_muerte_b:
	defb 010h,053h,001h,010h,0ach,001h,010h,097h,002h,020h,03ah,002h,0ffh,00ah,030h,001h	; ad7e  .S....... :...0.
	defb 0ffh	; ad8e

; ----------------------------------------------------------------------
; DATOS musica_letrero_a: Antes de empezar, la primera voz
;   0xad8f..0xada8  (25 bytes)
DATA_musica_letrero_a:
	defb 010h,0ach,001h,010h,053h,001h,010h,0ach,001h,010h,053h,001h,010h,01dh,001h,010h	; ad8f  ....S.....S.....
	defb 053h,001h,010h,01dh,001h,010h,053h,001h,0ffh	; ad9f  S.....S..

; ----------------------------------------------------------------------
; DATOS musica_letrero_b: La segunda
;   0xada8..0xadca  (34 bytes)
DATA_musica_letrero_b:
	defb 008h,0aah,000h,008h,0aah,000h,008h,0d6h,000h,008h,0d6h,000h,008h,0aah,000h,008h	; ada8  ................
	defb 0aah,000h,018h,08fh,000h,008h,0aah,000h,010h,0d6h,000h,010h,0e2h,000h,03eh,0d6h	; adb8  ..............>.
	defb 000h,0ffh	; adc8

; ----------------------------------------------------------------------
; DATOS ruido_de_paso: Al andar
;   0xadca..0xadd1  (7 bytes)
DATA_ruido_de_paso:
	defb 002h,0d0h,000h,002h,080h,000h,0ffh	; adca

; ----------------------------------------------------------------------
; DATOS ruido_del_helicoptero: Las aspas
;   0xadd1..0xaddb  (10 bytes)
DATA_ruido_del_helicoptero:
	defb 008h,030h,000h,004h,010h,000h,008h,050h,000h,0ffh	; add1  .0.....P..

; ----------------------------------------------------------------------
; DATOS ruido_de_disparo_en_el_mar: El disparo bajo el agua
;   0xaddb..0xade5  (10 bytes)
DATA_ruido_de_disparo_en_el_mar:
	defb 003h,0a0h,000h,003h,0b0h,000h,003h,0c0h,000h,0ffh	; addb  ..........

; ----------------------------------------------------------------------
; DATOS registros_del_video: Los ocho registros del chip de video
;   0xade5..0xaded  (8 bytes)
DATA_registros_del_video:
	defb 002h,0a2h,006h,0ffh,003h,038h,007h,001h	; ade5  .....8..

; ----------------------------------------------------------------------
; DATOS lista_portada: Que dibujos y en que sitio
;   0xaded..0xadfd  (16 bytes)
DATA_lista_portada:
	defb 000h,000h,008h,001h,000h,089h,002h,001h,08bh,003h,002h,0a6h,004h,000h,04ch,0ffh	; aded  ..............L.

; ----------------------------------------------------------------------
; DATOS lista_menu: Los del menu
;   0xadfd..0xae1c  (31 bytes)
DATA_lista_menu:
	defb 000h,000h,04bh,001h,001h,0cbh,002h,000h,0a7h,003h,002h,027h,004h,000h,0abh,004h	; adfd  ..K........'....
	defb 002h,02bh,005h,000h,0ebh,005h,002h,06bh,006h,001h,02bh,006h,002h,0abh,0ffh	; ae0d  .+.....k..+....

; ----------------------------------------------------------------------
; DATOS lista_dos_jugadores: Los de cuantos joysticks
;   0xae1c..0xae29  (13 bytes)
DATA_lista_dos_jugadores:
	defb 000h,001h,00bh,001h,001h,067h,002h,001h,06bh,003h,001h,0abh,0ffh	; ae1c  .....g..k....

; ----------------------------------------------------------------------
; DATOS lista_marcadores: Los de abajo
;   0xae29..0xae36  (13 bytes)
DATA_lista_marcadores:
	defb 000h,002h,0a1h,001h,002h,0adh,002h,002h,0e2h,003h,002h,0edh,0ffh	; ae29  .............

; ----------------------------------------------------------------------
; DATOS lista_escena_1: Los del aire
;   0xae36..0xae52  (28 bytes)
DATA_lista_escena_1:
	defb 000h,000h,052h,001h,000h,0a5h,002h,001h,0c0h,003h,001h,0e0h,004h,001h,0f5h,005h	; ae36  ..R.............
	defb 002h,00ch,006h,000h,01dh,007h,000h,000h,008h,000h,002h,0ffh	; ae46  ............

; ----------------------------------------------------------------------
; DATOS lista_escena_2: Los de la fabrica
;   0xae52..0xae98  (70 bytes)
DATA_lista_escena_2:
	defb 000h,000h,000h,000h,000h,01eh,001h,000h,002h,001h,002h,062h,002h,000h,062h,002h	; ae52  ...........b..b.
	defb 000h,078h,002h,001h,0a2h,002h,001h,0b8h,003h,000h,06ch,003h,001h,006h,003h,001h	; ae62  .x........l.....
	defb 012h,004h,000h,02fh,004h,001h,0afh,005h,000h,022h,005h,000h,024h,005h,000h,03ah	; ae72  .../....."..$..:
	defb 005h,000h,03ch,006h,000h,02ch,006h,000h,032h,007h,000h,026h,007h,000h,038h,008h	; ae82  ..<..,..2..&..8.
	defb 001h,0ach,008h,001h,0b1h,0ffh	; ae92

; ----------------------------------------------------------------------
; DATOS lista_escena_3: Los del mar
;   0xae98..0xae9f  (7 bytes)
DATA_lista_escena_3:
	defb 000h,000h,040h,001h,000h,05eh,0ffh	; ae98

; ----------------------------------------------------------------------
; DATOS lista_escena_4: Los de la sala
;   0xae9f..0xaec4  (37 bytes)
DATA_lista_escena_4:
	defb 000h,000h,000h,001h,000h,01eh,002h,002h,040h,003h,002h,05eh,004h,000h,002h,004h	; ae9f  ........@..^....
	defb 000h,010h,005h,002h,042h,005h,002h,050h,006h,000h,040h,006h,001h,040h,007h,000h	; aeaf  ....B..P..@..@..
	defb 05eh,007h,001h,05eh,0ffh	; aebf

; ----------------------------------------------------------------------
; DATOS dibujos_portada: Donde esta cada uno
;   0xaec4..0xaece  (10 bytes)
DATA_dibujos_portada:
	defb 024h,0afh,037h,0afh,047h,0afh,053h,0afh,069h,0afh	; aec4  $.7.G.S.i.

; ----------------------------------------------------------------------
; DATOS dibujos_menu: Donde esta cada uno
;   0xaece..0xaedc  (14 bytes)
DATA_dibujos_menu:
	defb 073h,0afh,07dh,0afh,089h,0afh,090h,0afh,097h,0afh,0a6h,0afh,0b3h,0afh	; aece  s.}...........

; ----------------------------------------------------------------------
; DATOS dibujos_dos_jugadores: Donde esta cada uno
;   0xaedc..0xaee4  (8 bytes)
DATA_dibujos_dos_jugadores:
	defb 07dh,0afh,0c1h,0afh,0c6h,0afh,0d4h,0afh	; aedc  }.......

; ----------------------------------------------------------------------
; DATOS dibujos_marcadores: Donde esta cada uno
;   0xaee4..0xaeec  (8 bytes)
DATA_dibujos_marcadores:
	defb 0e3h,0afh,0f1h,0afh,0feh,0afh,003h,0b0h	; aee4  ........

; ----------------------------------------------------------------------
; DATOS dibujos_escena_1: Donde esta cada uno
;   0xaeec..0xaefe  (18 bytes)
DATA_dibujos_escena_1:
	defb 008h,0b0h,010h,0b0h,020h,0b0h,024h,0b0h,062h,0b0h,066h,0b0h,0ach,0b0h,0eah,0b0h	; aeec  .... .$.b.f.....
	defb 014h,0b1h	; aefc

; ----------------------------------------------------------------------
; DATOS dibujos_escena_2: Donde esta cada uno
;   0xaefe..0xaf10  (18 bytes)
DATA_dibujos_escena_2:
	defb 031h,0b1h,05bh,0b1h,079h,0b1h,081h,0b1h,08bh,0b1h,091h,0b1h,097h,0b1h,09dh,0b1h	; aefe  1.[.y...........
	defb 0a3h,0b1h	; af0e

; ----------------------------------------------------------------------
; DATOS dibujos_escena_3: Donde esta cada uno
;   0xaf10..0xaf14  (4 bytes)
DATA_dibujos_escena_3:
	defb 0a8h,0b1h,0ceh,0b1h	; af10

; ----------------------------------------------------------------------
; DATOS dibujos_escena_4: Donde esta cada uno
;   0xaf14..0xaf24  (16 bytes)
DATA_dibujos_escena_4:
	defb 0f4h,0b1h,0fah,0b1h,000h,0b2h,006h,0b2h,00ch,0b2h,02ah,0b2h,048h,0b2h,05ah,0b2h	; af14  ..........*.H.Z.

; ----------------------------------------------------------------------
; DATOS dibujos: Todos: ancho, alto y caracteres
;   0xaf24..0xb26c  (840 bytes)
DATA_dibujos:
	defb 011h,001h,01fh,02bh,020h,024h,024h,000h,020h,028h,02ah,029h,028h,02ah,01fh,02ch	; af24  ...+ $$. (*)(*.,
	defb 024h,028h,027h,00eh,001h,026h,01fh,02bh,02bh,000h,02ch,01fh,022h,025h,000h,025h	; af34  $('..&.++.,."%.%
	defb 02ch,021h,008h,00ah,001h,02bh,000h,000h,01fh,000h,000h,02bh,000h,000h,01fh,014h	; af44  ,!...+.....+....
	defb 001h,007h,000h,031h,039h,038h,033h,000h,026h,01fh,02bh,02bh,000h,02ch,01fh,022h	; af54  ...1983.&.++.,."
	defb 025h,000h,025h,02ch,021h,008h,001h,029h,02ah,022h,02bh,022h,027h,02ch,02bh,008h	; af64  %.%,!..)*"+"',+.
	defb 001h,024h,000h,029h,025h,01fh,02fh,022h,02ah,00ah,001h,024h,024h,000h,029h,025h	; af74  .$.)%./"*..$$.)%
	defb 01fh,02fh,022h,02ah,02bh,001h,005h,031h,000h,032h,000h,033h,001h,005h,034h,000h	; af84  ./"*+..1.2.3..4.
	defb 035h,000h,036h,00dh,001h,029h,02ah,01fh,020h,02ch,024h,020h,022h,000h,028h,027h	; af94  5.6..)*. ,$ ".('
	defb 025h,02fh,00bh,001h,027h,028h,02ah,026h,01fh,025h,000h,029h,025h,01fh,02fh,00ch	; afa4  %/..'(*&.%.)%./.
	defb 001h,01fh,02ah,020h,01fh,021h,022h,000h,025h,022h,02dh,022h,025h,001h,003h,031h	; afb4  ..* .!".%"-"%..1
	defb 000h,032h,00ch,001h,028h,027h,022h,000h,009h,028h,02fh,02bh,02ch,024h,020h,00ah	; afc4  .2..('"..(/+,$ .
	defb 00dh,001h,02ch,00eh,028h,000h,009h,028h,02fh,02bh,02ch,024h,020h,00ah,02bh,00ch	; afd4  ..,.(..(/+,$ .+.
	defb 001h,00bh,09dh,09eh,09dh,09eh,09dh,09eh,09dh,09eh,09dh,09eh,00dh,00bh,001h,0a4h	; afe4  ................
	defb 0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,00ch,003h,001h,00fh,010h,011h,003h	; aff4  ................
	defb 001h,012h,013h,014h,003h,002h,060h,078h,072h,097h,085h,091h,007h,002h,060h,064h	; b004  ......`xr.....`d
	defb 068h,06ch,072h,078h,07dh,097h,081h,085h,087h,08bh,08fh,091h,002h,001h,070h,07fh	; b014  hlrx}.........p.
	defb 00ch,005h,0c0h,0c0h,070h,076h,090h,08ah,08eh,0c1h,0c1h,0c1h,090h,076h,0c0h,0c0h	; b024  ....pv.......v..
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,070h,066h,06ah,0c0h,0c0h,088h,079h,093h,06eh,074h,082h	; b034  .....pfj...y.nt.
	defb 088h,086h,093h,074h,0c0h,0c0h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; b044  ...t............
	defb 06eh,07eh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,002h,001h	; b054  n~..............
	defb 083h,089h,011h,004h,099h,076h,0c1h,0c1h,0c1h,08dh,083h,083h,094h,0bfh,0bfh,06fh	; b064  .....v.........o
	defb 075h,07ah,094h,06fh,075h,0c0h,0c0h,076h,07ah,094h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh	; b074  uz.ou..vz.......
	defb 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,062h,082h,093h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,061h	; b084  ......b........a
	defb 065h,069h,073h,08ch,065h,098h,069h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,061h,092h,06dh	; b094  eis.e.i......a.m
	defb 0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,003h,014h,001h,002h,002h,001h,002h,002h	; b0a4  ................
	defb 001h,002h,002h,001h,002h,002h,004h,002h,002h,09ah,001h,002h,09bh,001h,002h,09ch	; b0b4  ................
	defb 001h,002h,001h,002h,002h,001h,002h,002h,001h,002h,002h,001h,002h,002h,001h,002h	; b0c4  ................
	defb 002h,001h,002h,002h,001h,002h,002h,001h,002h,002h,001h,002h,002h,001h,002h,002h	; b0d4  ................
	defb 001h,002h,002h,001h,002h,002h,002h,014h,001h,003h,001h,003h,001h,003h,001h,003h	; b0e4  ................
	defb 001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h	; b0f4  ................
	defb 001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h	; b104  ................
	defb 01bh,001h,0b9h,0bah,0b9h,0bah,0b9h,0bah,0b9h,0bah,0b9h,0bah,0b9h,0bah,0b9h,0bah	; b114  ................
	defb 0b9h,0bah,0b9h,0bah,0b9h,0bah,0b9h,0bah,0b9h,0bah,0b9h,0bah,0b9h,002h,014h,001h	; b124  ................
	defb 003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h	; b134  ................
	defb 003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h	; b144  ................
	defb 003h,001h,003h,001h,003h,004h,006h,01ch,001h,004h,005h,005h,005h,005h,005h,005h	; b154  ................
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; b164  ................
	defb 005h,005h,005h,005h,006h,006h,001h,004h,005h,005h,005h,005h,006h,008h,001h,004h	; b174  ................
	defb 005h,005h,005h,005h,005h,005h,006h,002h,002h,017h,018h,019h,01ah,002h,002h,01bh	; b184  ................
	defb 01ch,01dh,01eh,002h,002h,0ffh,0ffh,0ffh,0ffh,002h,002h,0feh,0feh,0feh,0feh,003h	; b194  ................
	defb 001h,004h,005h,006h,002h,012h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h	; b1a4  ................
	defb 001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h	; b1b4  ................
	defb 001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,002h,012h,001h,002h,001h,002h	; b1c4  ................
	defb 001h,002h,001h,002h,001h,002h,001h,002h,001h,002h,001h,002h,001h,002h,001h,002h	; b1d4  ................
	defb 001h,002h,001h,002h,001h,002h,001h,002h,001h,002h,001h,002h,001h,002h,001h,002h	; b1e4  ................
	defb 002h,002h,0b1h,0a9h,0adh,0b2h,002h,002h,0a9h,0b3h,0b4h,0afh,002h,002h,0adh,0b6h	; b1f4  ................
	defb 0b5h,0abh,002h,002h,0b8h,0afh,0abh,0b7h,00eh,002h,0a9h,0a9h,0a9h,0a9h,0a9h,0a9h	; b204  ................
	defb 0a9h,0a9h,0a9h,0a9h,0a9h,0a9h,0a9h,0a9h,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; b214  ................
	defb 0aah,0aah,0aah,0aah,0aah,0aah,00eh,002h,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach	; b224  ................
	defb 0ach,0ach,0ach,0ach,0ach,0ach,0abh,0abh,0abh,0abh,0abh,0abh,0abh,0abh,0abh,0abh	; b234  ................
	defb 0abh,0abh,0abh,0abh,002h,008h,0adh,0aeh,0adh,0aeh,0adh,0aeh,0adh,0aeh,0adh,0aeh	; b244  ................
	defb 0adh,0aeh,0adh,0aeh,0adh,0aeh,002h,008h,0b0h,0afh,0b0h,0afh,0b0h,0afh,0b0h,0afh	; b254  ................
	defb 0b0h,0afh,0b0h,0afh,0b0h,0afh,0b0h,0afh	; b264  ........

; ----------------------------------------------------------------------
; DATOS caracteres_repetidos: Ocho lineas y cuantas veces va
;   0xb26c..0xb356  (234 bytes)
DATA_caracteres_repetidos:
	defb 000h,000h,000h,000h,00eh,01fh,03fh,07fh,004h,000h,000h,001h,007h,00fh,09fh,0ffh	; b26c  ......?.........
	defb 0ffh,004h,000h,000h,0f3h,0ffh,0ffh,0fdh,0fbh,0fbh,004h,078h,0feh,0ffh,0feh,0fdh	; b27c  ...........x....
	defb 0fdh,0ffh,0ffh,006h,000h,000h,000h,098h,0fch,0fch,0feh,0ffh,006h,000h,000h,000h	; b28c  ................
	defb 000h,000h,041h,0f3h,0ffh,005h,000h,000h,000h,000h,000h,0e0h,0fch,0ffh,004h,0ffh	; b29c  ..A.............
	defb 0ffh,0f7h,0dfh,0bfh,0ffh,03eh,01ch,004h,0fdh,0ffh,0edh,0f3h,0ffh,03ch,000h,000h	; b2ac  .....>.......<..
	defb 002h,0ffh,07fh,0a7h,0ffh,0ffh,07fh,01eh,000h,004h,0ffh,0dfh,0dfh,0efh,0f3h,0f9h	; b2bc  ................
	defb 030h,000h,004h,0ffh,0feh,0edh,0d3h,0fdh,0f6h,0f0h,060h,002h,0ffh,0feh,0fch,0ech	; b2cc  0.........`.....
	defb 080h,000h,000h,000h,006h,0e7h,0fbh,0fch,07fh,01eh,000h,000h,000h,003h,01fh,01fh	; b2dc  ................
	defb 01fh,01fh,01fh,01fh,01fh,01fh,003h,0ffh,000h,000h,000h,000h,000h,000h,0ffh,003h	; b2ec  ................
	defb 0ffh,000h,018h,03ch,03ch,018h,000h,0ffh,005h,038h,07ch,07ch,038h,0feh,07ch,07ch	; b2fc  ...<<....8||8.||
	defb 0eeh,004h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,002h,000h,000h,000h,000h,0ffh	; b30c  ................
	defb 0ffh,0ffh,0ffh,002h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,002h,00fh,00fh,00fh	; b31c  ................
	defb 00fh,00fh,00fh,00fh,00fh,002h,0ffh,0ffh,0ffh,0ffh,0f0h,0f0h,0f0h,0f0h,002h,0ffh	; b32c  ................
	defb 0ffh,0ffh,0ffh,00fh,00fh,00fh,00fh,002h,0f0h,0f0h,0f0h,0f0h,0ffh,0ffh,0ffh,0ffh	; b33c  ................
	defb 002h,00fh,00fh,00fh,00fh,0ffh,0ffh,0ffh,0ffh,002h	; b34c  ..........

; ----------------------------------------------------------------------
; DATOS caracteres: Los caracteres: letras, cifras, ladrillos, nubes, monte y
;   barco
;   0xb356..0xb51e  (456 bytes)
DATA_caracteres:
	defb 000h,07fh,07fh,07fh,000h,077h,077h,077h,000h,07fh,07fh,07fh,000h,0f7h,0f7h,0f7h	; b356  .....www........
	defb 000h,07eh,07eh,07eh,000h,0f6h,0f6h,0f6h,000h,07fh,07fh,07fh,000h,077h,077h,000h	; b366  .~~~.........ww.
	defb 000h,07fh,07fh,07fh,000h,0f7h,0f7h,000h,000h,07eh,07eh,07eh,000h,0f6h,0f6h,000h	; b376  .........~~~....
	defb 03ch,042h,099h,0a1h,0a5h,099h,042h,03ch,080h,08eh,011h,010h,00eh,001h,011h,00eh	; b386  <B....B<........
	defb 000h,03eh,008h,008h,008h,008h,028h,038h,000h,022h,024h,028h,030h,028h,024h,022h	; b396  .>....(8."$(0($"
	defb 001h,001h,001h,001h,001h,001h,001h,001h,080h,080h,080h,080h,080h,080h,080h,080h	; b3a6  ................
	defb 081h,081h,081h,081h,081h,081h,081h,081h,000h,022h,022h,02ah,02ah,02ah,02ah,014h	; b3b6  .........""****.
	defb 000h,002h,006h,002h,002h,002h,007h,000h,000h,000h,01ch,020h,018h,004h,038h,000h	; b3c6  ........... ..8.
	defb 000h,000h,0e0h,040h,040h,040h,040h,000h,000h,006h,009h,001h,006h,008h,00fh,000h	; b3d6  ...@@@@.........
	defb 000h,000h,024h,034h,02ch,024h,024h,000h,000h,000h,0e0h,090h,090h,090h,0e0h,000h	; b3e6  ..$4,$$.........
	defb 006h,002h,0fdh,07eh,000h,0feh,0cfh,028h,00eh,0ddh,0beh,000h,0f2h,09ah,09fh,0fdh	; b3f6  ...~...(........
	defb 0ffh,080h,080h,087h,08fh,09fh,0bfh,0aah,0ffh,001h,001h,0e1h,0f1h,0f9h,0fdh,055h	; b406  ...............U
	defb 0aah,0bfh,09fh,08fh,087h,080h,080h,0ffh,055h,0fdh,0f9h,0f1h,0e1h,001h,001h,0ffh	; b416  ........U.......
	defb 000h,000h,007h,007h,00fh,02fh,02fh,02fh,000h,000h,0e0h,0e0h,0f0h,0d4h,0d4h,0d4h	; b426  .....///........
	defb 02fh,02fh,02fh,00fh,004h,007h,000h,000h,0d4h,0d4h,0d4h,0b0h,020h,0e0h,000h,000h	; b436  ///......... ...
	defb 000h,008h,014h,022h,022h,03eh,022h,022h,000h,01ch,022h,020h,020h,020h,022h,01ch	; b446  ..."">"".."   ".
	defb 000h,03ch,012h,012h,012h,012h,012h,03ch,000h,03eh,020h,020h,03ch,020h,020h,03eh	; b456  .<.....<.>  <  >
	defb 000h,01ch,022h,020h,020h,02eh,022h,01ch,000h,03eh,008h,008h,008h,008h,008h,03eh	; b466  .."  ."..>.....>
	defb 000h,020h,020h,020h,020h,020h,020h,03eh,000h,022h,036h,02ah,02ah,022h,022h,022h	; b476  .      >."6**"""
	defb 000h,022h,032h,032h,02ah,026h,026h,022h,000h,01ch,022h,022h,022h,022h,022h,01ch	; b486  ."22*&&"..""""".
	defb 000h,03ch,022h,022h,03ch,020h,020h,020h,000h,03ch,022h,022h,03ch,028h,024h,022h	; b496  .<""<   .<""<($"
	defb 000h,01ch,022h,020h,01ch,002h,022h,01ch,000h,03eh,008h,008h,008h,008h,008h,008h	; b4a6  .." .."..>......
	defb 000h,022h,022h,022h,014h,014h,008h,008h,000h,022h,022h,014h,008h,014h,022h,022h	; b4b6  .""".....""...""
	defb 000h,022h,022h,014h,008h,008h,008h,008h,000h,01ch,022h,026h,02ah,032h,022h,01ch	; b4c6  .""......."&*2".
	defb 000h,008h,018h,008h,008h,008h,008h,01ch,000h,01ch,022h,022h,004h,008h,010h,03eh	; b4d6  ..........""...>
	defb 000h,03eh,004h,008h,004h,002h,022h,01ch,000h,004h,00ch,014h,014h,03eh,004h,004h	; b4e6  .>...."......>..
	defb 000h,03eh,020h,03ch,002h,002h,022h,01ch,000h,00ch,010h,020h,03ch,022h,022h,01ch	; b4f6  .> <..".... <"".
	defb 000h,03eh,002h,004h,008h,008h,008h,008h,000h,01ch,022h,022h,01ch,022h,022h,01ch	; b506  .>........""."".
	defb 000h,01ch,022h,022h,01eh,002h,004h,018h	; b516  ..""....

; ----------------------------------------------------------------------
; DATOS colores: Los colores, repetidos: cuantos y cual. Se cargan tambien
;   como caracteres, y salen garabatos que no usa nadie
;   0xb51e..0xb5f9  (219 bytes)
DATA_colores:
	defb 0f4h,008h,032h,008h,02ch,008h,0a7h,008h,0f4h,008h,032h,008h,0c4h,008h,0a7h,008h	; b51e  ..2.,.....2.....
	defb 0f4h,008h,032h,008h,0c4h,004h,0cch,004h,0a7h,008h,0f4h,008h,032h,008h,0c4h,002h	; b52e  ..2.........2...
	defb 022h,006h,024h,008h,0c4h,008h,0a7h,008h,0f4h,008h,032h,008h,02ch,008h,024h,008h	; b53e  ".$.......2.,.$.
	defb 0c4h,008h,0a7h,008h,0f4h,008h,02ch,008h,024h,008h,0c4h,008h,0a7h,008h,0f4h,008h	; b54e  ......,.$.......
	defb 02ch,008h,0c4h,008h,0a7h,008h,0f4h,008h,0cch,005h,0c2h,003h,044h,005h,042h,003h	; b55e  ,...........D.B.
	defb 044h,005h,04ch,003h,0f4h,008h,0cch,005h,0c2h,003h,0f4h,008h,0cch,004h,0c2h,004h	; b56e  D.L.............
	defb 044h,005h,042h,003h,044h,005h,04ch,003h,0f4h,008h,022h,005h,023h,003h,044h,005h	; b57e  D.B.D.L...".#.D.
	defb 042h,003h,044h,005h,04ch,003h,0f4h,008h,044h,005h,04ch,003h,0f4h,008h,023h,008h	; b58e  B.D.L...D.L...#.
	defb 0c2h,008h,042h,008h,04ch,008h,07ah,008h,0f4h,008h,022h,003h,023h,005h,044h,003h	; b59e  ..B.L.z...".#.D.
	defb 04ch,005h,014h,018h,04fh,008h,047h,008h,040h,008h,040h,001h,090h,006h,040h,002h	; b5ae  L...O.G.@.@...@.
	defb 0a0h,006h,040h,002h,080h,006h,040h,002h,0c0h,006h,040h,002h,0f0h,006h,040h,001h	; b5be  ..@...@...@...@.
	defb 0a0h,008h,070h,008h,0e0h,008h,0f0h,008h,02ah,080h,000h,001h,00fh,001h,004h,006h	; b5ce  ..p.....*.......
	defb 000h,001h,007h,001h,004h,006h,007h,001h,000h,007h,00fh,001h,000h,007h,006h,001h	; b5de  ................
	defb 000h,007h,003h,008h,002h,008h,00ch,008h,004h,008h,0ffh	; b5ee  ...........

; ----------------------------------------------------------------------
; DATOS colores_letras: Los de las letras
;   0xb5f9..0xb60c  (19 bytes)
DATA_colores_letras:
	defb 060h,030h,0f0h,020h,040h,018h,0f0h,008h,00fh,040h,030h,020h,0d0h,020h,0f0h,0d8h	; b5f9  `0. @....@0 . ..
	defb 0f0h,000h,0ffh	; b609

; ----------------------------------------------------------------------
; DATOS sprites_guardados: Setenta y cinco sprites de 16 x 16
;   0xb60c..0xbf6c  (2400 bytes)
DATA_sprites_guardados:
	defb 001h,003h,007h,007h,007h,007h,003h,007h,00fh,01bh,01bh,01dh,0ffh,0ffh,0fch,080h	; b60c  ................
	defb 0f0h,0f8h,0fch,0c0h,080h,0c0h,0fch,0e0h,080h,0b8h,0f8h,0e0h,0f8h,0fch,07ch,03eh	; b61c  ..............|>
	defb 020h,020h,020h,020h,000h,030h,07ch,078h,070h,064h,064h,022h,000h,000h,000h,000h	; b62c      .0|xpdd"....
	defb 000h,000h,000h,03ch,044h,03ch,001h,01fh,07fh,041h,000h,000h,000h,000h,000h,000h	; b63c  ...<D<...A......
	defb 003h,007h,00fh,00fh,00fh,00fh,007h,00fh,01fh,01fh,017h,01bh,01fh,00fh,00fh,00fh	; b64c  ................
	defb 0e0h,0f0h,0f8h,080h,000h,080h,0f8h,0c0h,000h,070h,0f0h,0e0h,0b0h,0b0h,060h,0b0h	; b65c  .........p....`.
	defb 080h,080h,040h,040h,000h,060h,0f8h,0f0h,0e0h,0e0h,0e8h,064h,000h,000h,000h,000h	; b66c  ..@@.`.....d....
	defb 000h,000h,000h,078h,088h,078h,002h,03eh,0feh,082h,000h,000h,040h,040h,080h,040h	; b67c  ...x.x.>....@@.@
	defb 003h,007h,00fh,00fh,00fh,00fh,007h,00fh,01fh,01fh,01fh,01fh,01fh,00bh,00dh,00dh	; b68c  ................
	defb 0e0h,0f0h,0f8h,080h,000h,080h,0f8h,0c0h,000h,070h,0f0h,0e0h,0f0h,0f0h,0e0h,0f0h	; b69c  .........p......
	defb 020h,020h,040h,040h,000h,060h,0f8h,0f0h,0e0h,0e0h,0e0h,060h,000h,004h,002h,002h	; b6ac    @@.`.....`....
	defb 000h,000h,000h,078h,088h,078h,002h,03eh,0feh,082h,000h,000h,000h,000h,000h,000h	; b6bc  ...x.x.>........
	defb 001h,003h,007h,007h,007h,007h,003h,007h,00fh,01bh,01bh,01dh,0ffh,0efh,0f0h,080h	; b6cc  ................
	defb 0f0h,0f8h,0fch,0c0h,080h,0c0h,0fch,0e0h,080h,0b8h,0f8h,0f0h,0f8h,0fch,07ch,03eh	; b6dc  ..............|>
	defb 020h,020h,020h,020h,000h,030h,07ch,078h,070h,064h,064h,022h,000h,010h,00ch,000h	; b6ec      .0|xpdd"....
	defb 000h,000h,000h,03ch,044h,03ch,001h,01fh,07fh,041h,000h,000h,000h,000h,000h,000h	; b6fc  ...<D<...A......
	defb 0f0h,070h,070h,07eh,07fh,079h,037h,03fh,03fh,07ch,0feh,0f6h,0f6h,0e0h,080h,000h	; b70c  .pp~.y7??|......
	defb 000h,000h,000h,000h,000h,0bch,0feh,0ffh,0ffh,0efh,0c7h,047h,046h,044h,000h,000h	; b71c  ...........GFD..
	defb 000h,007h,00fh,001h,000h,006h,008h,000h,000h,003h,001h,001h,001h,001h,001h,003h	; b72c  ................
	defb 000h,0c0h,0efh,0e0h,0c0h,040h,000h,000h,000h,010h,028h,0a8h,0a8h,0a8h,080h,0c0h	; b73c  .....@....(.....
	defb 000h,000h,022h,062h,0e2h,0e3h,0f7h,0ffh,0ffh,07fh,03dh,000h,000h,000h,000h,000h	; b74c  .."b......=.....
	defb 000h,001h,007h,06fh,06fh,07fh,03eh,0fch,0fch,0ech,09eh,0feh,07eh,00eh,00eh,00fh	; b75c  ...oo.>.....~...
	defb 003h,001h,01dh,015h,015h,014h,008h,000h,000h,000h,002h,003h,007h,0f7h,003h,000h	; b76c  ................
	defb 0c0h,080h,080h,080h,080h,080h,0c0h,000h,000h,010h,060h,000h,080h,0f0h,0e0h,000h	; b77c  ..........`.....
	defb 00fh,01fh,03fh,03eh,03ch,03eh,01fh,03fh,03ch,03ch,02fh,016h,0ffh,0efh,0f0h,080h	; b78c  ..?><>.?<</.....
	defb 080h,0c0h,0e0h,000h,000h,000h,0e0h,000h,000h,0c0h,0c0h,060h,0f8h,0fch,03eh,000h	; b79c  ...........`..>.
	defb 040h,040h,080h,081h,002h,0c1h,0e0h,0c0h,0c3h,0c3h,0d0h,069h,000h,010h,00ch,000h	; b7ac  @@.........i....
	defb 000h,000h,000h,0e0h,020h,0e0h,008h,0f8h,0f8h,008h,000h,080h,000h,000h,000h,000h	; b7bc  .... ...........
	defb 0f0h,070h,077h,05bh,037h,03fh,03ch,036h,036h,03eh,078h,070h,070h,060h,040h,000h	; b7cc  .pw[7?<66>xpp`@.
	defb 000h,000h,0bch,0feh,0ffh,0ffh,0efh,0c7h,047h,046h,044h,000h,000h,000h,000h,000h	; b7dc  ........GFD.....
	defb 007h,00fh,008h,024h,048h,040h,003h,009h,009h,001h,001h,001h,003h,000h,000h,000h	; b7ec  ...$H@..........
	defb 0ech,0e3h,040h,000h,000h,000h,010h,028h,0a8h,0a8h,0a8h,080h,0c0h,000h,000h,000h	; b7fc  ..@....(........
	defb 000h,000h,000h,000h,000h,022h,062h,0e2h,0e3h,0f7h,0ffh,0ffh,07fh,03dh,000h,000h	; b80c  ....."b......=..
	defb 000h,002h,006h,00eh,00eh,01eh,07ch,06ch,06ch,03ch,0fch,0ech,0dah,0eeh,00eh,00fh	; b81c  ......|ll<......
	defb 000h,000h,000h,003h,001h,01dh,015h,015h,015h,008h,000h,000h,000h,002h,0c7h,037h	; b82c  ...............7
	defb 000h,000h,000h,0c0h,080h,080h,080h,090h,090h,0c0h,002h,012h,024h,010h,0f0h,0e0h	; b83c  ............$...
	defb 000h,038h,07ch,0feh,07ch,000h,039h,013h,03ah,03bh,03bh,013h,013h,011h,07fh,080h	; b84c  .8|.|.9.:;;.....
	defb 0c0h,0c0h,0e0h,060h,070h,03fh,09fh,0c7h,05fh,0f0h,0d0h,0d0h,0dfh,08fh,0ffh,000h	; b85c  ...`p?.._.......
	defb 000h,010h,038h,038h,038h,000h,039h,013h,013h,013h,03bh,03ah,03bh,011h,07fh,080h	; b86c  ..888.9...;:;...
	defb 0c0h,0c0h,0e0h,060h,070h,03fh,09fh,0c7h,0dfh,0dfh,0f0h,05fh,0dfh,08fh,0ffh,000h	; b87c  ...`p?....._....
	defb 03eh,066h,0cbh,099h,099h,0d3h,066h,03dh,000h,000h,000h,000h,000h,000h,000h,000h	; b88c  >f....f=........
	defb 0aah,000h,019h,03ch,04eh,072h,03ch,05dh,000h,000h,000h,000h,000h,000h,000h,000h	; b89c  ...<Nr<]........
	defb 03dh,066h,0c3h,0b9h,09dh,0c3h,066h,03eh,000h,000h,000h,000h,000h,000h,000h,000h	; b8ac  =f....f>........
	defb 055h,000h,019h,034h,076h,06eh,02ch,0bah,000h,000h,000h,000h,000h,000h,000h,000h	; b8bc  U..4vn,.........
	defb 000h,07dh,0ffh,000h,007h,003h,001h,001h,001h,001h,000h,00ch,004h,000h,080h,07fh	; b8cc  .}..............
	defb 000h,0beh,0ffh,000h,0e0h,0f0h,018h,00ch,006h,0ffh,0ffh,0ffh,0feh,0fch,001h,0feh	; b8dc  ................
	defb 000h,006h,00fh,000h,007h,003h,001h,001h,001h,001h,000h,03ch,01ch,000h,080h,07fh	; b8ec  ...........<....
	defb 000h,060h,0f0h,000h,0e0h,0f0h,018h,00ch,006h,0ffh,0ffh,0ffh,0feh,0fch,001h,0feh	; b8fc  .`..............
	defb 000h,000h,000h,000h,00eh,0feh,0e0h,00fh,007h,007h,001h,000h,000h,000h,000h,000h	; b90c  ................
	defb 000h,000h,000h,000h,000h,03ch,0feh,0feh,00eh,0feh,0ffh,073h,03bh,01fh,000h,000h	; b91c  .....<.....s;...
	defb 000h,000h,030h,030h,030h,010h,018h,01fh,01fh,007h,001h,000h,000h,000h,000h,000h	; b92c  ..000...........
	defb 000h,000h,000h,000h,000h,03ch,0feh,0feh,0feh,0feh,0ffh,043h,023h,01fh,000h,000h	; b93c  .....<.....C#...
	defb 000h,000h,000h,000h,000h,000h,007h,003h,001h,003h,007h,000h,000h,000h,000h,000h	; b94c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0e0h,0f0h,0e0h,000h,000h,000h,000h,000h,000h	; b95c  ................
	defb 000h,000h,000h,000h,000h,000h,001h,003h,003h,001h,000h,000h,000h,000h,000h,000h	; b96c  ................
	defb 000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,080h,000h,000h,000h,000h,000h,000h	; b97c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,03ch,076h,0c3h,001h,000h,000h	; b98c  ..........<v....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,060h,0e2h,0f7h,03ch,018h	; b99c  ...........`..<.
	defb 000h,018h,03ch,076h,0c3h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9ac  ..<v............
	defb 000h,000h,000h,060h,0e2h,0f7h,03ch,018h,000h,000h,000h,000h,000h,000h,000h,000h	; b9bc  ...`..<.........
	defb 000h,000h,000h,000h,000h,007h,00fh,002h,00fh,01fh,00fh,002h,007h,007h,01fh,07fh	; b9cc  ................
	defb 000h,000h,000h,000h,00fh,03fh,0f0h,037h,09fh,0d7h,090h,01fh,04fh,04fh,0efh,0ffh	; b9dc  .....?.7....OO..
	defb 000h,000h,000h,000h,000h,007h,00fh,002h,007h,007h,007h,002h,007h,007h,01fh,07fh	; b9ec  ................
	defb 000h,000h,000h,000h,00fh,03fh,0f0h,030h,01fh,050h,050h,05fh,04fh,04ch,0ech,0ffh	; b9fc  .....?.0.PP_OL..
	defb 0ffh,0f8h,07fh,03fh,015h,04fh,063h,037h,07fh,037h,060h,040h,000h,000h,000h,000h	; ba0c  ...?.Oc7.7`@....
	defb 0ffh,0f0h,0ffh,0ffh,055h,0ffh,0f0h,0e7h,0fdh,0e1h,0c0h,0c0h,000h,000h,000h,000h	; ba1c  ....U...........
	defb 0ffh,0c7h,07fh,03fh,01ah,00fh,003h,037h,07fh,037h,000h,000h,000h,000h,000h,000h	; ba2c  ...?...7.7......
	defb 0ffh,00fh,0ffh,0ffh,0aah,0ffh,0f0h,0e1h,0fdh,0e7h,0c0h,0c0h,000h,000h,000h,000h	; ba3c  ................
	defb 007h,00fh,01fh,03fh,03dh,03dh,03fh,01fh,007h,00fh,00fh,019h,010h,031h,063h,084h	; ba4c  ...?==?......1c.
	defb 0f0h,0f8h,0fch,0feh,0beh,0beh,0fch,0f0h,0f0h,0f8h,0fch,0ceh,0c6h,084h,002h,000h	; ba5c  ................
	defb 00fh,01fh,03fh,07fh,07dh,07dh,03fh,00fh,00fh,01fh,03fh,076h,064h,026h,011h,012h	; ba6c  ..?.}}?...?vd&..
	defb 0e0h,0f0h,0f8h,0fch,0bch,0bch,0fch,0f8h,0e0h,0f0h,0f0h,060h,070h,018h,00ch,002h	; ba7c  ...........`p...
	defb 00fh,01fh,03fh,03fh,03fh,03fh,018h,00fh,000h,000h,000h,000h,000h,000h,000h,000h	; ba8c  ..????..........
	defb 0f0h,0f8h,0fch,0f4h,0f4h,0ech,018h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h	; ba9c  ................
	defb 000h,001h,003h,003h,006h,00ch,038h,070h,070h,038h,00ch,006h,003h,003h,001h,000h	; baac  ......8pp8......
	defb 000h,080h,0c0h,0c0h,060h,030h,01ch,00eh,00eh,01ch,030h,060h,0c0h,0c0h,080h,000h	; babc  ....`0....0`....
	defb 000h,000h,018h,03eh,03fh,01fh,01eh,00ch,00ch,01eh,01fh,03fh,03eh,018h,000h,000h	; bacc  ...>?......?>...
	defb 000h,000h,018h,07ch,0fch,0f8h,078h,030h,030h,078h,0f8h,0fch,07ch,018h,000h,000h	; badc  ...|..x00x..|...
	defb 000h,000h,000h,00fh,01fh,03fh,07fh,056h,056h,07fh,03fh,01fh,00fh,000h,000h,000h	; baec  .....?.VV.?.....
	defb 000h,000h,000h,0f0h,0f8h,0fch,0feh,06ah,06ah,0feh,0fch,0f8h,0f0h,000h,000h,000h	; bafc  .......jj.......
	defb 000h,000h,000h,00fh,01fh,03fh,07fh,069h,069h,07fh,03fh,01fh,00fh,000h,000h,000h	; bb0c  .....?.ii.?.....
	defb 000h,000h,000h,0f0h,0f8h,0fch,0feh,096h,096h,0feh,0fch,0f8h,0f0h,000h,000h,000h	; bb1c  ................
	defb 000h,000h,000h,000h,000h,003h,007h,00bh,00fh,006h,003h,000h,000h,000h,000h,000h	; bb2c  ................
	defb 000h,000h,000h,000h,000h,0c0h,0a0h,0d0h,0f8h,0f0h,060h,000h,000h,000h,000h,000h	; bb3c  ..........`.....
	defb 000h,000h,003h,00dh,01bh,01fh,03fh,03dh,02fh,01fh,01bh,00eh,001h,000h,000h,000h	; bb4c  ......?=/.......
	defb 000h,000h,000h,0d0h,0b8h,0f8h,0b0h,0d8h,0f8h,0f8h,0d0h,0e0h,0c0h,000h,000h,000h	; bb5c  ................
	defb 000h,003h,007h,019h,03eh,07fh,02fh,077h,0f9h,0ffh,07fh,03dh,01bh,003h,001h,000h	; bb6c  ....>./w...=....
	defb 000h,080h,0e8h,0dch,0fch,0feh,0eeh,0fch,0dbh,0e7h,0feh,0b8h,0f8h,0c0h,080h,000h	; bb7c  ................
	defb 001h,004h,01ch,030h,000h,008h,080h,040h,038h,090h,082h,020h,010h,013h,001h,000h	; bb8c  ...0...@8.. ....
	defb 0c0h,040h,080h,036h,004h,000h,022h,007h,009h,040h,002h,008h,018h,080h,030h,080h	; bb9c  .@.6.."..@....0.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,00fh,01fh,01bh,007h,001h,000h,000h	; bbac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0d0h,0b8h,0f8h,0bch,0f0h,0c0h,000h,000h	; bbbc  ................
	defb 000h,000h,000h,006h,00bh,015h,03fh,017h,03bh,07eh,07fh,01dh,00fh,003h,000h,000h	; bbcc  ......?.;~......
	defb 000h,000h,000h,000h,0e0h,098h,070h,0f8h,0b4h,0feh,0e0h,0f6h,0c3h,000h,000h,000h	; bbdc  ......p.........
	defb 003h,00dh,03eh,07eh,0ffh,0f7h,04fh,03fh,036h,001h,003h,001h,023h,007h,012h,039h	; bbec  ..>~..O?6...#..9
	defb 0e0h,0f0h,0fch,0eah,0f7h,0ffh,0bah,0d8h,0f0h,0c8h,0e0h,060h,0c0h,0b8h,0f8h,012h	; bbfc  ...........`....
	defb 003h,019h,031h,000h,0c6h,050h,023h,045h,020h,005h,000h,002h,001h,000h,002h,000h	; bc0c  ..1..P#E .......
	defb 000h,0d0h,018h,062h,008h,00ch,062h,068h,024h,010h,0c0h,000h,000h,040h,080h,000h	; bc1c  ...b..bh$....@..
	defb 000h,000h,000h,000h,000h,00ch,01eh,00eh,00eh,006h,002h,000h,000h,000h,000h,000h	; bc2c  ................
	defb 000h,000h,000h,000h,000h,000h,01ch,03ch,07ch,078h,040h,000h,000h,000h,000h,000h	; bc3c  .......<|x@.....
	defb 000h,000h,038h,03ch,07eh,07eh,03eh,006h,002h,000h,000h,000h,000h,000h,000h,000h	; bc4c  ..8<~~>.........
	defb 000h,00ch,01eh,03fh,03fh,07eh,060h,040h,000h,000h,000h,000h,000h,000h,000h,000h	; bc5c  ...??~`@........
	defb 000h,000h,000h,000h,000h,000h,00eh,03ch,078h,0f8h,0f8h,070h,070h,000h,000h,000h	; bc6c  .......<x..pp...
	defb 000h,000h,000h,000h,000h,000h,018h,04ch,00eh,01fh,01fh,03fh,03fh,01eh,006h,000h	; bc7c  .......L...??...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,002h,010h,030h,0e8h,0e8h,030h	; bc8c  ............0..0
	defb 000h,000h,000h,000h,000h,000h,040h,000h,008h,000h,010h,002h,007h,007h,003h,000h	; bc9c  ......@.........
	defb 000h,000h,000h,000h,000h,001h,007h,00fh,00fh,007h,001h,000h,000h,000h,000h,000h	; bcac  ................
	defb 000h,000h,000h,000h,000h,080h,0e0h,0f0h,0f0h,0e0h,080h,000h,000h,000h,000h,000h	; bcbc  ................
	defb 000h,000h,001h,007h,007h,00fh,00eh,01ch,01ch,00eh,00fh,007h,007h,001h,000h,000h	; bccc  ................
	defb 000h,000h,080h,0e0h,0e0h,0f0h,070h,038h,038h,070h,0f0h,0e0h,0e0h,080h,000h,000h	; bcdc  ......p88p......
	defb 000h,003h,00eh,018h,030h,020h,060h,040h,040h,060h,020h,030h,018h,00eh,003h,000h	; bcec  ....0 `@@` 0....
	defb 000h,0c0h,070h,018h,00ch,004h,006h,002h,002h,006h,004h,00ch,018h,070h,0c0h,000h	; bcfc  ..p..........p..
	defb 007h,01ch,030h,060h,040h,0c0h,080h,080h,080h,080h,0c0h,040h,060h,030h,01ch,007h	; bd0c  ..0`@......@`0..
	defb 0e0h,038h,00ch,006h,002h,003h,001h,001h,001h,001h,003h,002h,006h,00ch,038h,0e0h	; bd1c  .8............8.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd2c  ................
	defb 003h,007h,003h,001h,000h,040h,000h,001h,008h,011h,003h,007h,002h,000h,009h,003h	; bd3c  .....@..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd4c  ................
	defb 001h,004h,0e0h,04fh,082h,020h,004h,0c0h,000h,001h,018h,000h,006h,04eh,00eh,005h	; bd5c  ...O. .......N..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd6c  ................
	defb 000h,000h,000h,000h,004h,012h,000h,004h,040h,004h,02eh,088h,022h,041h,00ch,01fh	; bd7c  ........@..."A..
	defb 000h,000h,007h,007h,00fh,04fh,04eh,04fh,02ch,029h,027h,04fh,026h,007h,000h,000h	; bd8c  .....ONO,)'O&...
	defb 000h,000h,060h,0a0h,0b0h,032h,074h,074h,034h,092h,074h,072h,0e2h,0e0h,000h,000h	; bd9c  ..`..2tt4.tr....
	defb 000h,000h,00ch,01eh,01eh,03ch,03ch,018h,008h,0c1h,027h,02fh,006h,043h,000h,000h	; bdac  .....<<...'/.C..
	defb 000h,000h,010h,018h,048h,098h,031h,033h,01ah,0b8h,032h,072h,0e1h,0c2h,000h,000h	; bdbc  ....H.13..2r....
	defb 000h,000h,000h,00ch,01eh,00ch,000h,070h,07ch,038h,000h,086h,00fh,066h,003h,0c0h	; bdcc  .......p|8...f..
	defb 000h,000h,000h,020h,024h,004h,008h,059h,030h,004h,090h,038h,032h,060h,0c6h,000h	; bddc  ... $..Y0..82`..
	defb 000h,000h,000h,000h,000h,001h,008h,000h,001h,003h,021h,064h,000h,024h,006h,0c2h	; bdec  ..........!d.$..
	defb 000h,000h,000h,000h,000h,000h,0a0h,020h,040h,008h,010h,012h,040h,0e4h,066h,008h	; bdfc  ....... @...@.f.
	defb 000h,000h,000h,000h,004h,00ch,001h,001h,001h,003h,00bh,00ah,000h,000h,000h,000h	; be0c  ................
	defb 000h,000h,000h,000h,000h,080h,0c8h,0cch,0c0h,0e0h,068h,020h,000h,040h,000h,000h	; be1c  ..........h .@..
	defb 000h,000h,000h,000h,001h,020h,000h,064h,006h,004h,00ch,00ch,029h,000h,004h,000h	; be2c  ..... .d....)...
	defb 000h,000h,000h,000h,000h,000h,044h,064h,020h,060h,060h,030h,000h,010h,000h,000h	; be3c  ......Dd ``0....
	defb 000h,000h,000h,000h,000h,000h,000h,002h,000h,010h,090h,080h,000h,030h,0b1h,020h	; be4c  .............0. 
	defb 000h,000h,000h,000h,000h,000h,000h,010h,018h,008h,040h,089h,018h,01ch,00ch,022h	; be5c  ..........@...."
	defb 000h,000h,000h,000h,000h,000h,006h,007h,000h,000h,001h,001h,000h,000h,000h,000h	; be6c  ................
	defb 000h,000h,000h,000h,000h,000h,060h,060h,000h,080h,080h,080h,000h,000h,000h,000h	; be7c  ......``........
	defb 000h,000h,000h,000h,000h,038h,034h,000h,002h,000h,001h,001h,001h,000h,000h,000h	; be8c  .....84.........
	defb 000h,000h,000h,000h,000h,000h,038h,058h,000h,000h,000h,080h,080h,000h,000h,000h	; be9c  ......8X........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,010h,060h,064h,000h,000h,000h,001h	; beac  ..........`d....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,008h,006h,006h,040h,000h,000h	; bebc  .............@..
	defb 000h,000h,030h,00fh,003h,01fh,03fh,03fh,03fh,03fh,01fh,003h,00fh,030h,000h,000h	; becc  ..0...????...0..
	defb 000h,000h,000h,0c0h,0f0h,0f8h,0ech,0ech,0ech,0ech,0f8h,0f0h,0c0h,000h,000h,000h	; bedc  ................
	defb 000h,000h,000h,000h,000h,001h,003h,007h,007h,003h,001h,000h,000h,000h,000h,000h	; beec  ................
	defb 000h,000h,000h,000h,000h,080h,0c0h,0e0h,0e0h,0c0h,080h,000h,000h,000h,000h,000h	; befc  ................
	defb 000h,000h,000h,001h,003h,007h,00eh,01ch,01ch,00eh,007h,003h,001h,000h,000h,000h	; bf0c  ................
	defb 000h,000h,000h,080h,0c0h,0e0h,070h,038h,038h,070h,0e0h,0c0h,080h,000h,000h,000h	; bf1c  ......p88p......
	defb 000h,001h,003h,006h,00ch,018h,030h,060h,060h,030h,018h,00ch,006h,003h,001h,000h	; bf2c  ......0``0......
	defb 000h,080h,0c0h,060h,030h,018h,00ch,006h,006h,00ch,018h,030h,060h,0c0h,080h,000h	; bf3c  ...`0......0`...
	defb 001h,003h,006h,00ch,018h,030h,060h,0c0h,0c0h,060h,030h,018h,00ch,006h,003h,001h	; bf4c  .....0`..`0.....
	defb 080h,0c0h,060h,030h,018h,00ch,006h,003h,003h,006h,00ch,018h,030h,060h,0c0h,080h	; bf5c  ..`0........0`..

; ----------------------------------------------------------------------
; DATOS sprites_comunes: De donde, adonde y cuantos bytes
;   0xbf6c..0xbf82  (22 bytes)
DATA_sprites_comunes:
	defb 000h,000h,000h,010h,008h,040h,018h,00ah,040h,01ah,00ch,040h,01eh,00eh,080h,032h	; bf6c  .....@..@..@...2
	defb 01ah,020h,034h,01bh,020h,0ffh	; bf7c

; ----------------------------------------------------------------------
; DATOS sprites_comunes_girados: Los que se dibujan del otro lado
;   0xbf82..0xbf8c  (10 bytes)
DATA_sprites_comunes_girados:
	defb 008h,000h,008h,01ch,00ch,002h,033h,01ah,001h,0ffh	; bf82  ......3...

; ----------------------------------------------------------------------
; DATOS sprites_escena_1_lista: Los del aire
;   0xbf8c..0xbf9f  (19 bytes)
DATA_sprites_escena_1_lista:
	defb 022h,012h,080h,02ah,016h,080h,012h,029h,080h,035h,01ch,020h,037h,039h,060h,03bh	; bf8c  "..*...).5. 79`;
	defb 040h,060h,0ffh	; bf9c

; ----------------------------------------------------------------------
; DATOS girados_escena_1: Y girados
;   0xbf9f..0xbfa9  (10 bytes)
DATA_girados_escena_1:
	defb 026h,012h,004h,02eh,016h,004h,036h,01ch,001h,0ffh	; bf9f  &.....6...

; ----------------------------------------------------------------------
; DATOS sprites_escena_2_lista: Los de la fabrica
;   0xbfa9..0xbfb9  (16 bytes)
DATA_sprites_escena_2_lista:
	defb 02ah,027h,040h,02eh,027h,040h,012h,02dh,080h,035h,01ch,020h,037h,03ch,080h,0ffh	; bfa9  *'@.'@.-.5. 7<..

; ----------------------------------------------------------------------
; DATOS girados_escena_2: Y girados
;   0xbfb9..0xbfbd  (4 bytes)
DATA_girados_escena_2:
	defb 036h,01ch,001h,0ffh	; bfb9

; ----------------------------------------------------------------------
; DATOS sprites_escena_3_lista: Los del mar
;   0xbfbd..0xbfd0  (19 bytes)
DATA_sprites_escena_3_lista:
	defb 022h,01eh,080h,02ah,022h,040h,02ch,024h,020h,012h,031h,080h,035h,01dh,020h,03bh	; bfbd  "..*"@,$ .1.5. ;
	defb 043h,060h,0ffh	; bfcd

; ----------------------------------------------------------------------
; DATOS girados_escena_3: Y girados
;   0xbfd0..0xbfda  (10 bytes)
DATA_girados_escena_3:
	defb 026h,01eh,004h,02eh,022h,002h,036h,01dh,001h,0ffh	; bfd0  &...".6...

; ----------------------------------------------------------------------
; DATOS sprites_escena_4_lista: Los de la sala
;   0xbfda..0xbfea  (16 bytes)
DATA_sprites_escena_4_lista:
	defb 02ah,025h,040h,02eh,025h,040h,02ch,046h,020h,012h,035h,080h,03bh,047h,080h,0ffh	; bfda  *%@.%@,F .5.;G..

; ----------------------------------------------------------------------
; DATOS girados_escena_4: Y girados
;   0xbfea..0xbfee  (4 bytes)
DATA_girados_escena_4:
	defb 030h,046h,001h,0ffh	; bfea

; ----------------------------------------------------------------------
; DATOS resto_en_cifras: "08080808001C22221C": un caracter, escrito en
;   hexadecimal. No lo lee nadie
;   0xbfee..0xc000  (18 bytes)
DATA_resto_en_cifras:
	defb 030h,038h,030h,038h,030h,038h,030h,038h,030h,030h,031h,043h,032h,032h,032h,032h	; bfee  08080808001C2222
	defb 031h,043h	; bffe
