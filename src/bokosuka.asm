; ==========================================================================
; Bokosuka Wars - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; Etiquetas que no caen en ninguna posicion emitida del listado
; (destinos fuera del binario o dentro de una instruccion).
; ----------------------------------------------------------------------
L_941D:	equ 0x0941d

; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0x8012
;   0x8000..0x8012  (18 bytes)
DATA_cabecera:
	defb 041h,042h,012h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8000  AB..............
	defb 0f0h,0afh	; 8010

; ======================================================================
; CODIGO 0x8012..0x825d  (587 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL ARRANQUE Y EL TITULO =====
; ----------------------------------------------------------------------
inicio:
	jp empieza		;8012
pantalla_de_juego:		; apaga la pantalla, carga musica, caracteres y sprites
	call apaga		;8015   ; apaga la pantalla
	call 00041h		;8018   ; BIOS DISSCR - Inhibits the screen display
	call engancha_la_musica		;801b   ; pone la musica en la interrupcion, callada
	call carga_los_caracteres		;801e   ; carga los 256 caracteres y sus colores, en los tres tercios
	call carga_los_sprites		;8021
	ret			;8024
mira_el_boton:		; busca quien pulsa: el teclado, el primer mando, o nadie
	ld a,000h		;8025   ; el teclado
	ld b,a			;8027
	push bc			;8028
	call 000d8h		;8029   ; BIOS GTTRIG - Returns current trigger status
	pop bc			;802c
	cp 0ffh		;802d
	jr z,guarda_quien_pulsa		;802f
	ld a,001h		;8031   ; el primer mando
	ld b,a			;8033
	push bc			;8034
	call 000d8h		;8035   ; BIOS GTTRIG - Returns current trigger status
	pop bc			;8038
	cp 0ffh		;8039
	jr z,guarda_quien_pulsa		;803b
	ld b,003h		;803d   ; nadie
guarda_quien_pulsa:
	ld a,b			;803f
	ld (0deb0h),a		;8040   ; con que se juega: 0, teclado; 1 y 2, los mandos; 3, nadie
	ret			;8043
empieza:
	ei			;8044
	ld a,000h		;8045
	ld (0deabh),a		;8047   ; la vuelta, de 0 a 4
titulo:
	call 00090h		;804a   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	call pinta_el_titulo		;804d
	call engancha_la_musica		;8050   ; pone la musica en la interrupcion, callada
	call toca_el_titulo		;8053   ; pone la musica del titulo, una vez
	ld c,032h		;8056   ; cincuenta miradas antes de la demostracion
espera_en_el_titulo:
	call mira_el_boton		;8058   ; busca quien pulsa: el teclado, el primer mando, o nadie
	ld a,(0deb0h)		;805b   ; con que se juega: 0, teclado; 1 y 2, los mandos; 3, nadie
	cp 003h		;805e   ; ¿nadie?
	jr z,nadie_pulsa		;8060
	xor a			;8062   ; alguien ha pulsado: partida de verdad
	ld (0deafh),a		;8063   ; 1, es la demostracion
	jr boton_en_el_titulo		;8066
nadie_pulsa:
	ld d,0ffh		;8068   ; unas dos decimas
	call espera		;806a   ; espera D veces cien vueltas
	dec c			;806d
	jr nz,espera_en_el_titulo		;806e
	ld a,001h		;8070   ; pasa el tiempo: demostracion
	ld (0deafh),a		;8072   ; 1, es la demostracion
	ld a,003h		;8075
	ld (0deb0h),a		;8077   ; con que se juega: 0, teclado; 1 y 2, los mandos; 3, nadie

; ----------------------------------------------------------------------
; ===== LA PARTIDA =====
; ----------------------------------------------------------------------
a_la_demostracion:
	call pantalla_de_juego		;807a   ; apaga la pantalla, carga musica, caracteres y sprites
	call sprites_fijos		;807d   ; pone los sprites de DEMO; en la partida se esconden enseguida
otra_vuelta:
	ld hl,00248h		;8080   ; 584: las ultimas 16 columnas
	ld (0d772h),hl		;8083   ; la primera columna que se ve
	call monta_el_mapa		;8086   ; monta el mapa entero: lo fijo de tablas, lo demas al azar
	call monta_las_fichas		;8089   ; llena las 230 fichas desde las tablas
	call marcadores_fijos		;808c   ; pinta los signos fijos de arriba y de abajo, y un cuadro por vuelta
	call 00044h		;808f   ; BIOS ENASCR - Displays the screen
	xor a			;8092
	ld (0dec7h),a		;8093   ; hacia donde ha ido el rey: 3, a la derecha; 7, a la izquierda
	ld a,(0deafh)		;8096   ; 1, es la demostracion
	and a			;8099   ; la demostracion va sin musica
	jr nz,turno		;809a
	ld hl,0912eh		;809c   ; musica de la partida
	ld b,00dh		;809f   ; 13 interrupciones por nota
	ld c,001h		;80a1   ; en bucle
	call toca_la_pieza		;80a3   ; pone la pieza de HL: B, lo que dura una nota; C, 1, en bucle
	call esconde_los_sprites		;80a6   ; baja los 32 sprites fuera de la pantalla
turno:
	ld a,(0deb0h)		;80a9   ; con que se juega: 0, teclado; 1 y 2, los mandos; 3, nadie
	cp 003h		;80ac   ; en la demostracion no juega nadie
	jr nz,cambia_de_tropa		;80ae
	call mira_el_boton		;80b0   ; busca quien pulsa: el teclado, el primer mando, o nadie
	ld a,(0deb0h)		;80b3   ; con que se juega: 0, teclado; 1 y 2, los mandos; 3, nadie
	cp 003h		;80b6
	jr z,reparte_el_turno		;80b8
boton_en_el_titulo:		; Tambien vale en mitad de la demostracion
	call toca_la_salida		;80ba   ; pone la musica de salida y espera a que acabe
	ld a,000h		;80bd
	ld (0deafh),a		;80bf   ; 1, es la demostracion
	call esconde_los_sprites		;80c2   ; baja los 32 sprites fuera de la pantalla
	jr a_la_demostracion		;80c5
cambia_de_tropa:
	ld a,(0deb0h)		;80c7   ; con que se juega: 0, teclado; 1 y 2, los mandos; 3, nadie
	call 000d8h		;80ca   ; BIOS GTTRIG - Returns current trigger status
	cp 0ffh		;80cd
	jr nz,reparte_el_turno		;80cf
	ld a,(0deaah)		;80d1   ; a quien se manda: 0, a todos; 1, al rey; 2, a los soldados; 3, a los caballeros
	inc a			;80d4
	cp 004h		;80d5
	jr nz,guarda_la_tropa		;80d7
	xor a			;80d9   ; despues de los caballeros, todos
guarda_la_tropa:
	ld (0deaah),a		;80da   ; a quien se manda: 0, a todos; 1, al rey; 2, a los soldados; 3, a los caballeros
reparte_el_turno:
	call marca_la_tropa		;80dd   ; pinta arriba el rey, el soldado y el caballero, y senala a quien se manda
	call marcadores		;80e0   ; escribe los enemigos, los nuestros, la columna del rey y su fuerza
	ld a,(0deaah)		;80e3   ; a quien se manda: 0, a todos; 1, al rey; 2, a los soldados; 3, a los caballeros
	cp 000h		;80e6
	call z,turno_de_todos		;80e8   ; mueve a los cincuenta
	cp 001h		;80eb
	call z,turno_del_rey		;80ed   ; mueve solo al rey
	cp 002h		;80f0
	call z,turno_de_los_soldados		;80f2   ; mueve a los 39 soldados
	cp 003h		;80f5
	call z,turno_de_los_caballeros		;80f7   ; mueve a los diez caballeros
	jp mueve_a_los_nuestros		;80fa
turno_de_todos:		; mueve a los cincuenta
	ld hl,0deb1h		;80fd   ; del primero que se mueve...
	ld (hl),000h		;8100   ; del primero que se mueve...
	inc hl			;8102
	ld (hl),032h		;8103   ; del 0 al 49
	ld d,001h		;8105   ; casi sin espera: ya tarda bastante
	call espera		;8107   ; espera D veces cien vueltas
	ret			;810a
turno_del_rey:		; mueve solo al rey
	ld hl,0deb1h		;810b   ; del primero que se mueve...
	ld (hl),000h		;810e   ; del primero que se mueve...
	inc hl			;8110
	ld (hl),001h		;8111
	ld d,062h		;8113   ; mover a uno es rapido: espera mas
	call espera		;8115   ; espera D veces cien vueltas
	ret			;8118
turno_de_los_caballeros:		; mueve a los diez caballeros
	ld hl,0deb1h		;8119   ; del primero que se mueve...
	ld (hl),028h		;811c   ; del 40 al 49
	inc hl			;811e
	ld (hl),032h		;811f
	ld d,050h		;8121
	call espera		;8123   ; espera D veces cien vueltas
	ret			;8126
turno_de_los_soldados:		; mueve a los 39 soldados
	ld hl,0deb1h		;8127   ; del primero que se mueve...
	ld (hl),001h		;812a   ; del 1 al 39
	inc hl			;812c
	ld (hl),028h		;812d
	ld d,00ah		;812f
	call espera		;8131   ; espera D veces cien vueltas
	ret			;8134
mueve_a_los_nuestros:
	ld hl,0deb1h		;8135   ; del primero que se mueve...
	ld b,(hl)			;8138   ; del primero que se mueve...
	inc hl			;8139
	ld c,(hl)			;813a
otro_nuestro:
	call mueve_al_nuestro		;813b   ; mueve, o hace pelear, al personaje B
	inc b			;813e
	ld a,b			;813f
	cp c			;8140
	jr nz,otro_nuestro		;8141
	ld hl,(0d778h)		;8143   ; la columna del rey
	ld d,00ah		;8146
	call divide		;8148   ; L = HL entre D; H, el resto
	ld a,h			;814b   ; el resto: la ultima cifra
	ld (0deb5h),a		;814c   ; la ultima cifra de la columna del rey
	ld hl,(0d772h)		;814f   ; la primera columna que se ve
	ld d,064h		;8152
	call divide		;8154   ; L = HL entre D; H, el resto
	ld a,l			;8157
	ld (0deb6h),a		;8158   ; las centenas de la primera columna que se ve; nadie lo lee
	ld b,000h		;815b   ; el rey
	call ficha_de		;815d   ; HL = la ficha del personaje B
	ld e,(hl)			;8160
	inc hl			;8161
	ld d,(hl)			;8162
	ld hl,001f3h		;8163   ; 499: segun la columna del rey se mueven unos enemigos u otros
	rst 20h			;8166   ; compara HL y DE
	jr c,enemigos_del_tramo_1		;8167
	ld hl,0018fh		;8169   ; 399
	rst 20h			;816c   ; compara HL y DE
	jr c,enemigos_del_tramo_2		;816d
	ld hl,0012bh		;816f   ; 299
	rst 20h			;8172   ; compara HL y DE
	jr c,enemigos_del_tramo_3		;8173
	ld hl,000c7h		;8175   ; 199
	rst 20h			;8178   ; compara HL y DE
	jr c,enemigos_del_tramo_4		;8179
	ld hl,00063h		;817b   ; 99
	rst 20h			;817e   ; compara HL y DE
	jr c,enemigos_del_tramo_5		;817f
	ld hl,0deb3h		;8181   ; del primer enemigo que se mueve...
	ld (hl),0c8h		;8184   ; del 200 al 229: el castillo
	inc hl			;8186
	ld (hl),0e6h		;8187
	jp mueve_a_los_enemigos		;8189
enemigos_del_tramo_1:		; Del 500 en adelante
	ld hl,0deb3h		;818c   ; del primer enemigo que se mueve...
	ld (hl),032h		;818f   ; del 50 al 79
	inc hl			;8191
	ld (hl),050h		;8192
	jp mueve_a_los_enemigos		;8194
enemigos_del_tramo_2:		; Del 400 al 499
	ld hl,0deb3h		;8197   ; del primer enemigo que se mueve...
	ld (hl),050h		;819a   ; del 80 al 109
	inc hl			;819c
	ld (hl),06eh		;819d
	jp mueve_a_los_enemigos		;819f
enemigos_del_tramo_3:		; Del 300 al 399
	ld hl,0deb3h		;81a2   ; del primer enemigo que se mueve...
	ld (hl),06eh		;81a5   ; del 110 al 139
	inc hl			;81a7
	ld (hl),08ch		;81a8
	jp mueve_a_los_enemigos		;81aa
enemigos_del_tramo_4:		; Del 200 al 299
	ld hl,0deb3h		;81ad   ; del primer enemigo que se mueve...
	ld (hl),08ch		;81b0   ; del 140 al 169
	inc hl			;81b2
	ld (hl),0aah		;81b3
	jp mueve_a_los_enemigos		;81b5
enemigos_del_tramo_5:		; Del 100 al 199
	ld hl,0deb3h		;81b8   ; del primer enemigo que se mueve...
	ld (hl),0aah		;81bb   ; del 170 al 199
	inc hl			;81bd
	ld (hl),0c8h		;81be
	jp mueve_a_los_enemigos		;81c0
mueve_a_los_enemigos:
	ld hl,0deb3h		;81c3   ; del primer enemigo que se mueve...
	ld b,(hl)			;81c6   ; del primer enemigo que se mueve...
	inc hl			;81c7
	ld c,(hl)			;81c8
otro_enemigo:
	call mueve_al_enemigo		;81c9   ; mueve al enemigo B segun su clase
	inc b			;81cc
	ld a,b			;81cd
	cp c			;81ce
	jr nz,otro_enemigo		;81cf
	ld a,(0dec7h)		;81d1   ; hacia donde ha ido el rey: 3, a la derecha; 7, a la izquierda
	cp 003h		;81d4   ; ¿el rey iba a la derecha?
	call z,corre_a_la_derecha		;81d6   ; corre el mapa si el rey se acerca al borde derecho
	cp 007h		;81d9   ; ¿a la izquierda?
	call z,corre_a_la_izquierda		;81db   ; corre el mapa si el rey se acerca al borde izquierdo
	call pinta_el_mapa		;81de   ; pinta las 16 columnas que se ven
	jp mira_si_acaba		;81e1
corre_a_la_derecha:		; corre el mapa si el rey se acerca al borde derecho
	ld hl,(0d772h)		;81e4   ; la primera columna que se ve
	ld de,00248h		;81e7   ; ya esta en el extremo
	rst 20h			;81ea   ; compara HL y DE
	ret z			;81eb
	push hl			;81ec
	ld hl,(0d778h)		;81ed   ; las fichas de los 230 personajes, de ocho bytes; la primera, la del rey
	ex de,hl			;81f0
	pop hl			;81f1
	xor a			;81f2
	ex de,hl			;81f3
	sbc hl,de		;81f4
	ld de,0000bh		;81f6
	rst 20h			;81f9   ; compara HL y DE
	jr c,no_corre		;81fa   ; el rey va por la mitad izquierda
	ld hl,(0d772h)		;81fc   ; la primera columna que se ve
	inc hl			;81ff
	ld (0d772h),hl		;8200   ; la primera columna que se ve
no_corre:
	ret			;8203
corre_a_la_izquierda:		; corre el mapa si el rey se acerca al borde izquierdo
	ld hl,(0d772h)		;8204   ; la primera columna que se ve
	ld de,00000h		;8207   ; ya esta en el extremo
	rst 20h			;820a   ; compara HL y DE
	ret z			;820b
	push hl			;820c
	ld hl,(0d778h)		;820d   ; las fichas de los 230 personajes, de ocho bytes; la primera, la del rey
	ex de,hl			;8210
	pop hl			;8211
	xor a			;8212
	ex de,hl			;8213
	sbc hl,de		;8214
	ld de,00005h		;8216
	rst 20h			;8219   ; compara HL y DE
	jr nc,no_corre_2		;821a
	ld hl,(0d772h)		;821c   ; la primera columna que se ve
	dec hl			;821f
	ld (0d772h),hl		;8220   ; la primera columna que se ve
no_corre_2:
	ret			;8223

; ----------------------------------------------------------------------
; ===== LA PANTALLA =====
; ----------------------------------------------------------------------
carga_los_sprites:
	call 00069h		;8224   ; BIOS CLRSPR - Initialises all sprites
	ld hl,0a000h		;8227   ; dibujos de los sprites
	ld de,03800h		;822a
	ld bc,00600h		;822d   ; 48 dibujos de 32 bytes
	call 0005ch		;8230   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,0825dh		;8233   ; colores de los sprites
	ld hl,01b00h		;8236   ; los atributos de los sprites
	ld b,000h		;8239
otro_sprite:
	ld a,0c0h		;823b   ; escondido por abajo
	call 0004dh		;823d   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8240
	ld a,000h		;8241
	call 0004dh		;8243   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8246
	ld a,b			;8247
	sla a		;8248   ; cada dibujo son cuatro trozos
	sla a		;824a
	call 0004dh		;824c   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;824f
	ld a,(de)			;8250
	call 0004dh		;8251   ; BIOS WRTVRM - Writes data in VRAM
	inc de			;8254
	inc hl			;8255
	inc b			;8256
	ld a,b			;8257
	cp 018h		;8258   ; 24 sprites
	jr nz,otro_sprite		;825a
	ret			;825c

; ----------------------------------------------------------------------
; DATOS colores_de_los_sprites: El color de cada uno de los 24 sprites
;   0x825d..0x8275  (24 bytes)
DATA_colores_de_los_sprites:
	defb 004h,004h,007h,007h,006h,006h,006h,009h,009h,009h,009h,006h,006h,006h,006h,009h	; 825d  ................
	defb 009h,009h,009h,001h,001h,001h,00fh,004h	; 826d  ........

; ======================================================================
; CODIGO 0x8275..0x8324  (175 bytes)
; ======================================================================


pinta_el_titulo:
	ld a,00fh		;8275
	ld (0f3e9h),a		;8277   ; el color de la letra
	ld a,001h		;827a
	ld (0f3eah),a		;827c   ; el color del fondo
	ld a,001h		;827f
	ld (0f3ebh),a		;8281   ; el color del borde
	call 00072h		;8284   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels)
	call 00041h		;8287   ; BIOS DISSCR - Inhibits the screen display
	call apaga		;828a   ; apaga la pantalla
	call carga_los_sprites		;828d
	call 000cch		;8290   ; BIOS ERAFNK - Erases function key display
	ld hl,00080h		;8293   ; el texto, en x=128, y=104
	ld (0fcb7h),hl		;8296   ; donde se escribe en la pantalla: la x
	ld hl,00068h		;8299   ; en los dibujos de los caracteres, tercio 1
	ld (0fcb9h),hl		;829c   ; donde se escribe en la pantalla: la y
	ld de,08408h		;829f   ; texto del titulo
	call escribe_el_texto		;82a2   ; escribe el texto de DE hasta un FFh
	call carga_el_rotulo		;82a5
	ld a,000h		;82a8   ; el logotipo de ASCII, dos sprites
	ld de,09020h		;82aa
	call pon_el_sprite		;82ad   ; coloca el sprite A: D, la linea; E, la columna
	ld a,001h		;82b0
	ld de,09030h		;82b2
	call pon_el_sprite		;82b5   ; coloca el sprite A: D, la linea; E, la columna
	ld a,002h		;82b8   ; el de MSX, otros dos
	ld de,090c0h		;82ba
	call pon_el_sprite		;82bd   ; coloca el sprite A: D, la linea; E, la columna
	ld a,003h		;82c0
	ld de,090d0h		;82c2
	call pon_el_sprite		;82c5   ; coloca el sprite A: D, la linea; E, la columna
	ret			;82c8
enciende:		; enciende la pantalla
	ld b,0e3h		;82c9   ; con sprites dobles
	ld c,001h		;82cb
	call 00047h		;82cd   ; BIOS WRTVDP - Writes data in the VDP-register
	ret			;82d0
apaga:		; apaga la pantalla
	ld b,0e2h		;82d1
	ld c,001h		;82d3
	call 00047h		;82d5   ; BIOS WRTVDP - Writes data in the VDP-register
	ret			;82d8
carga_el_rotulo:
	ld hl,0a600h		;82d9   ; dibujos del titulo
	ld de,00000h		;82dc
	ld bc,003c0h		;82df   ; 120 caracteres
	call 0005ch		;82e2   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0a600h		;82e5   ; dibujos del titulo
	ld de,00800h		;82e8
	ld bc,003c0h		;82eb
	call 0005ch		;82ee   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0a9c0h		;82f1   ; colores del titulo
	ld de,02000h		;82f4
	ld bc,003c0h		;82f7
	call 0005ch		;82fa   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0a9c0h		;82fd   ; colores del titulo
	ld de,02800h		;8300
	ld bc,003c0h		;8303
	call 0005ch		;8306   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,01800h		;8309   ; fila 0, columna 0
	ld a,077h		;830c   ; 119, uno negro
	ld bc,00180h		;830e
	call 00056h		;8311   ; BIOS FILVRM - Fills VRAM with value
	ld hl,08324h		;8314   ; rotulo del titulo
	ld de,01880h		;8317
	ld bc,000c0h		;831a   ; seis filas
	call 0005ch		;831d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call 00044h		;8320   ; BIOS ENASCR - Displays the screen
	ret			;8323

; ----------------------------------------------------------------------
; DATOS rotulo_del_titulo: Seis filas de 32 caracteres: el rotulo BOKOSUKA
;   WARS
;   0x8324..0x83e4  (192 bytes)
DATA_rotulo_del_titulo:
	defb 077h,077h,077h,077h,077h,077h,000h,001h,004h,005h,008h,009h,00ch,00dh,010h,011h	; 8324  wwwwww..........
	defb 014h,015h,018h,019h,01ch,01dh,020h,021h,024h,025h,077h,077h,077h,077h,077h,077h	; 8334  ...... !$%wwwwww
	defb 077h,077h,077h,077h,077h,077h,002h,003h,006h,007h,00ah,00bh,00eh,00fh,012h,013h	; 8344  wwwwww..........
	defb 016h,017h,01ah,01bh,01eh,01fh,022h,023h,026h,027h,077h,077h,077h,077h,077h,077h	; 8354  ......"#&'wwwwww
	defb 077h,077h,077h,077h,077h,077h,028h,029h,02ch,02dh,030h,031h,034h,035h,038h,039h	; 8364  wwwwww(),-014589
	defb 03ch,03dh,040h,041h,044h,045h,048h,049h,04ch,04dh,077h,077h,077h,077h,077h,077h	; 8374  <=@ADEHILMwwwwww
	defb 077h,077h,077h,077h,077h,077h,02ah,02bh,02eh,02fh,032h,033h,036h,037h,03ah,03bh	; 8384  wwwwww*+./2367:;
	defb 03eh,03fh,042h,043h,046h,047h,04ah,04bh,04eh,04fh,077h,077h,077h,077h,077h,077h	; 8394  >?BCFGJKNOwwwwww
	defb 077h,077h,077h,077h,077h,077h,050h,051h,054h,055h,058h,059h,05ch,05dh,060h,061h	; 83a4  wwwwwwPQTUXY\]`a
	defb 064h,065h,068h,069h,06ch,06dh,070h,071h,074h,075h,077h,077h,077h,077h,077h,077h	; 83b4  dehilmpqtuwwwwww
	defb 077h,077h,077h,077h,077h,077h,052h,053h,056h,057h,05ah,05bh,05eh,05fh,062h,063h	; 83c4  wwwwwwRSVWZ[^_bc
	defb 066h,067h,06ah,06bh,06eh,06fh,072h,073h,076h,077h,077h,077h,077h,077h,077h,077h	; 83d4  fgjknorsvwwwwwww

; ======================================================================
; CODIGO 0x83e4..0x8408  (36 bytes)
; ======================================================================


borra_a_espacios:		; Escribe HL espacios. No la llama nadie
	ld a,020h		;83e4
	call 0008dh		;83e6   ; BIOS GRPPRT - Displays a character on the graphic screen
	dec hl			;83e9
	ld a,h			;83ea
	or l			;83eb
	jr nz,borra_a_espacios		;83ec
	ret			;83ee
escribe_el_texto:		; escribe el texto de DE hasta un FFh
	ld a,(de)			;83ef
	cp 0ffh		;83f0
	ret z			;83f2
	call 0008dh		;83f3   ; BIOS GRPPRT - Displays a character on the graphic screen
	inc de			;83f6
	jr escribe_el_texto		;83f7
pon_el_sprite:		; coloca el sprite A: D, la linea; E, la columna
	push de			;83f9
	call 00087h		;83fa   ; BIOS CALATR - Returns the address of the sprite attribute table
	pop de			;83fd
	ld a,d			;83fe
	call 0004dh		;83ff   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8402
	ld a,e			;8403
	call 0004dh		;8404   ; BIOS WRTVRM - Writes data in VRAM
	ret			;8407

; ----------------------------------------------------------------------
; DATOS texto_del_titulo: "by K.Sumii" y "1984 (C) ASCII Corp."
;   0x8408..0x842f  (39 bytes)
DATA_texto_del_titulo:
	defb 062h,079h,020h,04bh,02eh,053h,075h,06dh,069h,069h,00dh,00dh,020h,020h,020h,020h	; 8408  by K.Sumii..    
	defb 020h,020h,031h,039h,038h,034h,020h,028h,043h,029h,020h,041h,053h,043h,049h,049h	; 8418    1984 (C) ASCII
	defb 020h,043h,06fh,072h,070h,02eh,0ffh	; 8428

; ======================================================================
; CODIGO 0x842f..0x86cd  (670 bytes)
; ======================================================================


rotulo_de_ganar:		; pone los ocho sprites de BRAVO! YOU WIN
	ld a,00bh		;842f   ; BRAVO!, cuatro sprites
	ld de,02040h		;8431
	call pon_el_sprite		;8434   ; coloca el sprite A: D, la linea; E, la columna
	ld a,00ch		;8437
	ld de,02060h		;8439
	call pon_el_sprite		;843c   ; coloca el sprite A: D, la linea; E, la columna
	ld a,00dh		;843f
	ld de,02080h		;8441
	call pon_el_sprite		;8444   ; coloca el sprite A: D, la linea; E, la columna
	ld a,00eh		;8447
	ld de,020a0h		;8449
	call pon_el_sprite		;844c   ; coloca el sprite A: D, la linea; E, la columna
	ld a,00fh		;844f   ; YOU WIN, otros cuatro
	ld de,04840h		;8451
	call pon_el_sprite		;8454   ; coloca el sprite A: D, la linea; E, la columna
	ld a,010h		;8457
	ld de,04860h		;8459
	call pon_el_sprite		;845c   ; coloca el sprite A: D, la linea; E, la columna
	ld a,011h		;845f
	ld de,04880h		;8461
	call pon_el_sprite		;8464   ; coloca el sprite A: D, la linea; E, la columna
	ld a,012h		;8467
	ld de,048a0h		;8469
	call pon_el_sprite		;846c   ; coloca el sprite A: D, la linea; E, la columna
	ret			;846f
rotulo_de_perder:		; pone los siete sprites de WOW!! YOU LOSE
	ld a,004h		;8470   ; WOW!!, tres sprites
	ld de,02050h		;8472
	call pon_el_sprite		;8475   ; coloca el sprite A: D, la linea; E, la columna
	ld a,005h		;8478
	ld de,02070h		;847a
	call pon_el_sprite		;847d   ; coloca el sprite A: D, la linea; E, la columna
	ld a,006h		;8480
	ld de,02090h		;8482
	call pon_el_sprite		;8485   ; coloca el sprite A: D, la linea; E, la columna
	ld a,007h		;8488   ; YOU LOSE, cuatro
	ld de,04840h		;848a
	call pon_el_sprite		;848d   ; coloca el sprite A: D, la linea; E, la columna
	ld a,008h		;8490
	ld de,04860h		;8492
	call pon_el_sprite		;8495   ; coloca el sprite A: D, la linea; E, la columna
	ld a,009h		;8498
	ld de,04880h		;849a
	call pon_el_sprite		;849d   ; coloca el sprite A: D, la linea; E, la columna
	ld a,00ah		;84a0
	ld de,048a0h		;84a2
	call pon_el_sprite		;84a5   ; coloca el sprite A: D, la linea; E, la columna
	ret			;84a8
marca_la_tropa:		; pinta arriba el rey, el soldado y el caballero, y senala a quien se manda
	ld a,013h		;84a9   ; el rey
	ld de,0ff7eh		;84ab
	call pon_el_sprite		;84ae   ; coloca el sprite A: D, la linea; E, la columna
	ld a,014h		;84b1   ; el soldado
	ld de,0ff8fh		;84b3
	call pon_el_sprite		;84b6   ; coloca el sprite A: D, la linea; E, la columna
	ld a,015h		;84b9   ; el caballero
	ld de,0ffa0h		;84bb
	call pon_el_sprite		;84be   ; coloca el sprite A: D, la linea; E, la columna
	ld a,(0deaah)		;84c1   ; a quien se manda: 0, a todos; 1, al rey; 2, a los soldados; 3, a los caballeros
	ld c,a			;84c4
	ld b,001h		;84c5
otra_figura:
	ld a,012h		;84c7
	add a,b			;84c9
	call 00087h		;84ca   ; BIOS CALATR - Returns the address of the sprite attribute table
	inc hl			;84cd
	inc hl			;84ce
	inc hl			;84cf
	ld a,c			;84d0
	and a			;84d1
	ld a,00fh		;84d2   ; blanco: a todos
	jr z,pinta_la_figura		;84d4
	ld a,b			;84d6
	cp c			;84d7
	ld a,00fh		;84d8   ; blanco: a esta
	jr z,pinta_la_figura		;84da
	ld a,001h		;84dc   ; negra: no le toca
pinta_la_figura:
	call 0004dh		;84de   ; BIOS WRTVRM - Writes data in VRAM
	inc b			;84e1
	ld a,004h		;84e2
	cp b			;84e4
	jr nz,otra_figura		;84e5
	ret			;84e7
marcadores_fijos:		; pinta los signos fijos de arriba y de abajo, y un cuadro por vuelta
	ld h,000h		;84e8   ; fila 0, columna 2: los enemigos
	ld l,002h		;84ea
	call casilla_de_la_pantalla		;84ec   ; HL: la direccion de la fila H, columna L
	ld a,01eh		;84ef
	call 0004dh		;84f1   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;84f4
	ld a,01fh		;84f5   ; el igual
	call 0004dh		;84f7   ; BIOS WRTVRM - Writes data in VRAM
	ld h,000h		;84fa   ; columna 9: los nuestros
	ld l,009h		;84fc
	call casilla_de_la_pantalla		;84fe   ; HL: la direccion de la fila H, columna L
	ld a,01dh		;8501
	call 0004dh		;8503   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8506
	ld a,01fh		;8507
	call 0004dh		;8509   ; BIOS WRTVRM - Writes data in VRAM
	ld h,017h		;850c   ; fila 23: la "m" de los metros y la "K" del rey
	ld l,00dh		;850e
	call casilla_de_la_pantalla		;8510   ; HL: la direccion de la fila H, columna L
	ld a,02eh		;8513
	call 0004dh		;8515   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8518
	inc hl			;8519
	inc hl			;851a
	ld a,02fh		;851b
	call 0004dh		;851d   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0deabh)		;8520   ; la vuelta, de 0 a 4
	inc a			;8523   ; un cuadro rojo por cada vuelta
	ld b,a			;8524
	ld h,000h		;8525
	ld l,019h		;8527
	call casilla_de_la_pantalla		;8529   ; HL: la direccion de la fila H, columna L
otro_cuadro:
	ld a,01eh		;852c
	call 0004dh		;852e   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8531
	dec b			;8532
	jr nz,otro_cuadro		;8533
	ret			;8535
esconde_los_sprites:		; baja los 32 sprites fuera de la pantalla
	ld c,020h		;8536
	ld b,000h		;8538
esconde_otro:
	ld a,b			;853a
	call 00087h		;853b   ; BIOS CALATR - Returns the address of the sprite attribute table
	ld a,0c0h		;853e
	call 0004dh		;8540   ; BIOS WRTVRM - Writes data in VRAM
	inc b			;8543
	dec c			;8544
	jr nz,esconde_otro		;8545
	ret			;8547
sprites_fijos:		; pone los sprites de DEMO; en la partida se esconden enseguida
	ld a,000h		;8548
	ld de,09810h		;854a
	call pon_el_sprite		;854d   ; coloca el sprite A: D, la linea; E, la columna
	ld a,001h		;8550
	ld de,09820h		;8552
	call pon_el_sprite		;8555   ; coloca el sprite A: D, la linea; E, la columna
	ld a,002h		;8558
	ld de,098d0h		;855a
	call pon_el_sprite		;855d   ; coloca el sprite A: D, la linea; E, la columna
	ld a,003h		;8560
	ld de,098e0h		;8562
	call pon_el_sprite		;8565   ; coloca el sprite A: D, la linea; E, la columna
	ld a,016h		;8568   ; el cartel de DEMO, dos sprites uno encima de otro
	ld de,0af30h		;856a
	call pon_el_sprite		;856d   ; coloca el sprite A: D, la linea; E, la columna
	ld a,017h		;8570
	ld de,0af30h		;8572
	call pon_el_sprite		;8575   ; coloca el sprite A: D, la linea; E, la columna
	ret			;8578
toca_el_titulo:		; pone la musica del titulo, una vez
	ld hl,09230h		;8579   ; musica del titulo
	ld b,00dh		;857c
	ld c,002h		;857e
	call toca_la_pieza		;8580   ; pone la pieza de HL: B, lo que dura una nota; C, 1, en bucle
	ret			;8583
toca_la_salida:		; pone la musica de salida y espera a que acabe
	ld hl,087a7h		;8584   ; musica de salida
	ld b,00dh		;8587
	ld c,002h		;8589
	call toca_la_pieza		;858b   ; pone la pieza de HL: B, lo que dura una nota; C, 1, en bucle
espera_a_la_musica:
	ld a,(0d775h)		;858e   ; la musica: 0, callada; 1, en bucle; 2, una vez
	and a			;8591
	jr nz,espera_a_la_musica		;8592
	ret			;8594

; ----------------------------------------------------------------------
; ===== COMO ACABA =====
; ----------------------------------------------------------------------
mira_si_acaba:
	ld b,000h		;8595   ; ¿vive el rey?
	call ficha_de		;8597   ; HL = la ficha del personaje B
	push hl			;859a
	pop ix		;859b
	ld a,(ix+005h)		;859d   ; como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
	and a			;85a0
	jp z,has_perdido		;85a1
	ld b,0e5h		;85a4   ; el enemigo 229: ¿vive Ogereth?
	call ficha_de		;85a6   ; HL = la ficha del personaje B
	push hl			;85a9
	pop ix		;85aa
	ld a,(ix+005h)		;85ac   ; como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
	and a			;85af
	jr z,has_ganado		;85b0
	jp turno		;85b2
has_ganado:
	ld b,000h		;85b5
	call ficha_de		;85b7   ; HL = la ficha del personaje B
	push hl			;85ba
	pop ix		;85bb
	ld l,(ix+000h)		;85bd   ; su columna
	ld h,(ix+001h)		;85c0   ; su columna, la parte alta
	ld b,(ix+002h)		;85c3   ; su fila
	ld c,000h		;85c6
	ld a,030h		;85c8   ; el dibujo del rey
	call casilla_del_mapa		;85ca   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	call pinta_el_mapa		;85cd   ; pinta las 16 columnas que se ven
	call pausa_de_paso		;85d0   ; espera unas cuatro decimas
	call vacia_el_mapa		;85d3   ; pone las 6000 casillas a 20h, vacias
	ld a,(0deafh)		;85d6   ; 1, es la demostracion
	and a			;85d9
	jp nz,titulo		;85da
	ld hl,01840h		;85dd   ; fila 2, columna 0
	ld a,020h		;85e0   ; borra las filas de la 2 a la 21
	ld bc,00280h		;85e2
	call 00056h		;85e5   ; BIOS FILVRM - Fills VRAM with value
	call esconde_los_sprites		;85e8   ; baja los 32 sprites fuera de la pantalla
	call enciende		;85eb   ; enciende la pantalla
	call rotulo_de_ganar		;85ee   ; pone los ocho sprites de BRAVO! YOU WIN
	ld hl,09292h		;85f1   ; musica de ganar
	ld b,012h		;85f4   ; mas despacio: 18 interrupciones por nota
	ld c,002h		;85f6
	call toca_la_pieza		;85f8   ; pone la pieza de HL: B, lo que dura una nota; C, 1, en bucle
el_rey_se_centra:		; Anda solo hasta el medio, y luego baja
	ld b,000h		;85fb
	call ficha_de		;85fd   ; HL = la ficha del personaje B
	push hl			;8600
	pop ix		;8601
	ld l,(ix+000h)		;8603   ; su columna
	ld h,(ix+001h)		;8606   ; su columna, la parte alta
	ld b,(ix+002h)		;8609   ; su fila
	ld c,000h		;860c
	ld a,l			;860e
	srl a		;860f
	ld a,030h		;8611
	jr c,pinta_al_rey		;8613
	ld a,034h		;8615
pinta_al_rey:
	call casilla_del_mapa		;8617   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	call pinta_el_mapa		;861a   ; pinta las 16 columnas que se ven
	call pausa_de_paso		;861d   ; espera unas cuatro decimas
	ld e,(ix+000h)		;8620   ; su columna
	ld d,(ix+001h)		;8623   ; su columna, la parte alta
	ld b,(ix+002h)		;8626   ; su fila
	ld hl,(0d772h)		;8629   ; la primera columna que se ve
	ex de,hl			;862c
	xor a			;862d
	sbc hl,de		;862e
	ld de,00008h		;8630   ; ocho columnas desde el borde: el centro
	rst 20h			;8633   ; compara HL y DE
	jr z,el_rey_baja		;8634
	jr c,el_rey_a_la_derecha		;8636
	ld l,(ix+000h)		;8638   ; su columna
	ld h,(ix+001h)		;863b   ; su columna, la parte alta
	call borra_la_ficha		;863e   ; deja vacia la casilla de IX
	dec hl			;8641
	ld (ix+000h),l		;8642   ; su columna
	ld (ix+001h),h		;8645   ; su columna, la parte alta
	jp el_rey_se_centra		;8648   ; Anda solo hasta el medio, y luego baja
el_rey_a_la_derecha:
	ld l,(ix+000h)		;864b   ; su columna
	ld h,(ix+001h)		;864e   ; su columna, la parte alta
	call borra_la_ficha		;8651   ; deja vacia la casilla de IX
	inc hl			;8654
	ld (ix+000h),l		;8655   ; su columna
	ld (ix+001h),h		;8658   ; su columna, la parte alta
	jr el_rey_se_centra		;865b
el_rey_baja:
	ld a,(ix+002h)		;865d   ; su fila
	cp 009h		;8660   ; ¿ya esta en la fila de abajo?
	jr z,el_rey_grande		;8662
	call borra_la_ficha		;8664   ; deja vacia la casilla de IX
	inc a			;8667
	ld (ix+002h),a		;8668   ; su fila
	jp el_rey_se_centra		;866b   ; Anda solo hasta el medio, y luego baja
el_rey_grande:
	ld l,(ix+000h)		;866e   ; su columna
	ld h,(ix+001h)		;8671   ; su columna, la parte alta
	ld b,(ix+002h)		;8674   ; su fila
	ld c,000h		;8677
	ld a,020h		;8679   ; vacia
	call casilla_del_mapa		;867b   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	call pinta_el_mapa		;867e   ; pinta las 16 columnas que se ven
	ld de,09068h		;8681
	ld a,018h		;8684   ; el rey de 32x32: cuatro posturas
	ld hl,086cdh		;8686   ; colores del rey al ganar
	call pinta_la_figura_grande		;8689   ; tres sprites del mismo sitio, uno por color: A, el dibujo; HL, los colores; DE, donde
	call pausa_de_paso		;868c   ; espera unas cuatro decimas
	ld c,003h		;868f   ; tres veces
el_rey_saluda:
	ld a,019h		;8691
	call pinta_la_figura_grande		;8693   ; tres sprites del mismo sitio, uno por color: A, el dibujo; HL, los colores; DE, donde
	call pausa_de_paso		;8696   ; espera unas cuatro decimas
	ld a,01ah		;8699
	call pinta_la_figura_grande		;869b   ; tres sprites del mismo sitio, uno por color: A, el dibujo; HL, los colores; DE, donde
	call pausa_de_paso		;869e   ; espera unas cuatro decimas
	dec c			;86a1
	jr nz,el_rey_saluda		;86a2
	ld a,01bh		;86a4
	call pinta_la_figura_grande		;86a6   ; tres sprites del mismo sitio, uno por color: A, el dibujo; HL, los colores; DE, donde
acaba_la_musica:
	call pausa_de_paso		;86a9   ; espera unas cuatro decimas
	call pausa_de_paso		;86ac   ; espera unas cuatro decimas
	ld a,(0d775h)		;86af   ; la musica: 0, callada; 1, en bucle; 2, una vez
	and a			;86b2
	jr nz,acaba_la_musica		;86b3
	call esconde_los_sprites		;86b5   ; baja los 32 sprites fuera de la pantalla
	ld a,(0deabh)		;86b8   ; la vuelta, de 0 a 4
	inc a			;86bb
	cp 005h		;86bc   ; la quinta vuelta se repite
	jr z,vuelta_guardada		;86be
	ld (0deabh),a		;86c0   ; la vuelta, de 0 a 4
vuelta_guardada:
	xor a			;86c3
	ld (0deaah),a		;86c4   ; a quien se manda: 0, a todos; 1, al rey; 2, a los soldados; 3, a los caballeros
	call apaga		;86c7   ; apaga la pantalla
	jp otra_vuelta		;86ca

; ----------------------------------------------------------------------
; DATOS colores_del_rey_al_ganar: Los tres colores del rey sentado: blanco,
;   azul y rojo
;   0x86cd..0x86d0  (3 bytes)
DATA_colores_del_rey_al_ganar:
	defb 00fh,004h,006h	; 86cd

; ======================================================================
; CODIGO 0x86d0..0x87a4  (212 bytes)
; ======================================================================


pausa_de_paso:		; espera unas cuatro decimas
	push de			;86d0
	ld d,0ffh		;86d1
	call espera		;86d3   ; espera D veces cien vueltas
	call espera		;86d6   ; espera D veces cien vueltas
	pop de			;86d9
	ret			;86da
pinta_la_figura_grande:		; tres sprites del mismo sitio, uno por color: A, el dibujo; HL, los colores; DE, donde
	push af			;86db
	push bc			;86dc
	push de			;86dd
	push hl			;86de
	push hl			;86df
	pop ix		;86e0
	ld c,003h		;86e2
	ld b,018h		;86e4   ; los sprites 24, 25 y 26
otro_color:
	push bc			;86e6
	push af			;86e7
	ld a,b			;86e8
	push de			;86e9
	call 00087h		;86ea   ; BIOS CALATR - Returns the address of the sprite attribute table
	pop de			;86ed
	ld a,d			;86ee
	call 0004dh		;86ef   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;86f2
	ld a,e			;86f3
	call 0004dh		;86f4   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;86f7
	push af			;86f8
	sla a		;86f9   ; por cuatro
	sla a		;86fb
	inc hl			;86fd
	call 0004dh		;86fe   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8701
	ld a,(ix+000h)		;8702   ; su columna
	call 0004dh		;8705   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;8708
	pop bc			;8709
	inc b			;870a
	add a,008h		;870b   ; el mismo dibujo del color siguiente
	inc ix		;870d
	dec c			;870f
	jr nz,otro_color		;8710
	pop hl			;8712
	pop de			;8713
	pop bc			;8714
	pop af			;8715
	ret			;8716
has_perdido:
	call pausa_de_paso		;8717   ; espera unas cuatro decimas
	call pausa_de_paso		;871a   ; espera unas cuatro decimas
	call pausa_de_paso		;871d   ; espera unas cuatro decimas
	call pausa_de_paso		;8720   ; espera unas cuatro decimas
	ld a,(0deafh)		;8723   ; 1, es la demostracion
	and a			;8726   ; en la demostracion, al titulo
	jp nz,titulo		;8727
	ld hl,01840h		;872a   ; fila 2, columna 0
	ld a,020h		;872d
	ld bc,00280h		;872f
	call 00056h		;8732   ; BIOS FILVRM - Fills VRAM with value
	call esconde_los_sprites		;8735   ; baja los 32 sprites fuera de la pantalla
	call enciende		;8738   ; enciende la pantalla
	call rotulo_de_perder		;873b   ; pone los siete sprites de WOW!! YOU LOSE
	ld hl,09334h		;873e   ; musica de perder
	ld b,012h		;8741
	ld c,002h		;8743
	call toca_la_pieza		;8745   ; pone la pieza de HL: B, lo que dura una nota; C, 1, en bucle
	ld c,00dh		;8748   ; trece pasos
	ld de,09000h		;874a
entra_ogereth:
	ld hl,087a4h		;874d   ; colores de ogereth al perder
	ld a,c			;8750
	srl a		;8751   ; los pasos, alternos
	ld a,01ch		;8753
	jr c,paso_de_ogereth		;8755
	ld a,01dh		;8757
paso_de_ogereth:
	call pinta_la_figura_grande		;8759   ; tres sprites del mismo sitio, uno por color: A, el dibujo; HL, los colores; DE, donde
	call pausa_de_paso		;875c   ; espera unas cuatro decimas
	ld a,e			;875f
	add a,008h		;8760
	ld e,a			;8762
	dec c			;8763
	jr nz,entra_ogereth		;8764
	ld c,00fh		;8766   ; quince carcajadas
se_rie:
	ld a,01eh		;8768
	call pinta_la_figura_grande		;876a   ; tres sprites del mismo sitio, uno por color: A, el dibujo; HL, los colores; DE, donde
	push de			;876d
	ld d,064h		;876e
	call espera		;8770   ; espera D veces cien vueltas
	pop de			;8773
	ld a,01fh		;8774
	call pinta_la_figura_grande		;8776   ; tres sprites del mismo sitio, uno por color: A, el dibujo; HL, los colores; DE, donde
	push de			;8779
	ld d,064h		;877a
	call espera		;877c   ; espera D veces cien vueltas
	pop de			;877f
	dec c			;8780
	jr nz,se_rie		;8781
	ld c,00fh		;8783   ; quince pasos mas
se_va_ogereth:
	ld a,c			;8785
	srl a		;8786
	ld a,01ch		;8788
	jr c,paso_de_vuelta		;878a
	ld a,01dh		;878c
paso_de_vuelta:
	call pinta_la_figura_grande		;878e   ; tres sprites del mismo sitio, uno por color: A, el dibujo; HL, los colores; DE, donde
	call pausa_de_paso		;8791   ; espera unas cuatro decimas
	ld a,e			;8794
	add a,008h		;8795
	ld e,a			;8797
	dec c			;8798
	jr nz,se_va_ogereth		;8799
espera_y_al_titulo:
	ld a,(0d775h)		;879b   ; la musica: 0, callada; 1, en bucle; 2, una vez
	and a			;879e
	jr nz,espera_y_al_titulo		;879f
	jp titulo		;87a1

; ----------------------------------------------------------------------
; DATOS colores_de_ogereth_al_perder: Los tres colores del dibujo del final
;   malo
;   0x87a4..0x87a7  (3 bytes)
DATA_colores_de_ogereth_al_perder:
	defb 00ah,004h,006h	; 87a4

; ----------------------------------------------------------------------
; DATOS musica_de_salida: La de empezar la partida: ocho notas a dos voces
;   0x87a7..0x87c9  (34 bytes)
DATA_musica_de_salida:
	defb 003h,0bah,001h,03eh,002h,07dh,000h,0d4h,002h,0cbh,000h,0eeh,003h,053h,001h,01ch	; 87a7  ...>.}.......S..
	defb 002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h	; 87b7  .}...}...}...}..
	defb 0ffh,0ffh	; 87c7

; ======================================================================
; CODIGO 0x87c9..0x87e2  (25 bytes)
; ======================================================================


borra_la_ficha:		; deja vacia la casilla de IX
	push af			;87c9
	push bc			;87ca
	push de			;87cb
	push hl			;87cc
	ld l,(ix+000h)		;87cd   ; su columna
	ld h,(ix+001h)		;87d0   ; su columna, la parte alta
	ld b,(ix+002h)		;87d3   ; su fila
	ld c,000h		;87d6
	ld a,020h		;87d8   ; vacia
	call casilla_del_mapa		;87da   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop hl			;87dd
	pop de			;87de
	pop bc			;87df
	pop af			;87e0
	ret			;87e1

; ----------------------------------------------------------------------
; DATOS relleno_1: FFh y 00h alternados
;   0x87e2..0x8800  (30 bytes)
DATA_relleno_1:
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 87e2  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 87f2  ..............

; ======================================================================
; CODIGO 0x8800..0x8fbd  (1981 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== UN PERSONAJE NUESTRO =====
; ----------------------------------------------------------------------
mueve_al_nuestro:		; mueve, o hace pelear, al personaje B
	push af			;8800
	push bc			;8801
	push de			;8802
	push hl			;8803
	call ficha_de		;8804   ; HL = la ficha del personaje B
	push hl			;8807
	pop ix		;8808
	ld a,(ix+005h)		;880a   ; como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
	and a			;880d   ; ¿vive?
	jr nz,vive		;880e
	ld d,002h		;8810   ; los muertos gastan el mismo rato
	call espera		;8812   ; espera D veces cien vueltas
	jp acaba_el_personaje		;8815
vive:
	cp 002h		;8818   ; 2 a 10: peleando
	jr c,anda		;881a
	cp 00bh		;881c   ; 11 en adelante: consumiendose
	jp c,pelea		;881e
	jp se_consume		;8821
anda:
	ld a,(0deafh)		;8824   ; 1, es la demostracion
	and a			;8827
	jp nz,direccion_de_la_demo		;8828   ; Los mandos de la demostracion: el azar
	ld a,(0deb0h)		;882b   ; con que se juega: 0, teclado; 1 y 2, los mandos; 3, nadie
	call 000d5h		;882e   ; BIOS GTSTCK - Returns the joystick status
	ld (0deb7h),a		;8831   ; hacia donde: 1, arriba; 3, derecha; 5, abajo; 7, izquierda
elige_la_casilla:
	ld l,(ix+000h)		;8834   ; su columna
	ld h,(ix+001h)		;8837   ; su columna, la parte alta
	ld a,(ix+002h)		;883a   ; su fila
	ld (0deb8h),a		;883d   ; la fila a la que quiere ir
	ld (0deb9h),hl		;8840   ; la columna a la que quiere ir
	ld a,000h		;8843
	ld (0debbh),a		;8845   ; 2, mira a la derecha: vale para el dibujo y suma en el combate
	ld a,(ix+003h)		;8848   ; su clase
	cp 000h		;884b   ; ¿es el rey?
	jr nz,segun_la_direccion		;884d
	ld a,(0deb7h)		;884f   ; hacia donde: 1, arriba; 3, derecha; 5, abajo; 7, izquierda
	ld (0dec7h),a		;8852   ; hacia donde ha ido el rey: 3, a la derecha; 7, a la izquierda
segun_la_direccion:
	ld a,(0deb7h)		;8855   ; hacia donde: 1, arriba; 3, derecha; 5, abajo; 7, izquierda
	cp 001h		;8858   ; ¿arriba?
	jr z,arriba		;885a
	cp 005h		;885c   ; ¿abajo?
	jr z,abajo		;885e
	cp 007h		;8860   ; ¿a la izquierda?
	jr z,izquierda		;8862
	cp 003h		;8864   ; ¿a la derecha?
	jr z,derecha		;8866
	jp que_hay_alli		;8868
arriba:
	ld a,(0deb8h)		;886b   ; la fila a la que quiere ir
	cp 000h		;886e
	jr z,que_hay_alli		;8870
	dec a			;8872
	ld (0deb8h),a		;8873   ; la fila a la que quiere ir
	jr que_hay_alli		;8876
abajo:
	ld a,(0deb8h)		;8878   ; la fila a la que quiere ir
	cp 009h		;887b
	jr z,que_hay_alli		;887d
	inc a			;887f
	ld (0deb8h),a		;8880   ; la fila a la que quiere ir
	jr que_hay_alli		;8883
izquierda:
	ld hl,(0deb9h)		;8885   ; la columna a la que quiere ir
	ld de,00000h		;8888
	rst 20h			;888b   ; compara HL y DE
	jr z,que_hay_alli		;888c
	dec hl			;888e
	ld (0deb9h),hl		;888f   ; la columna a la que quiere ir
	jr que_hay_alli		;8892
derecha:
	ld hl,(0deb9h)		;8894   ; la columna a la que quiere ir
	ld de,00257h		;8897   ; 599, la ultima
	rst 20h			;889a   ; compara HL y DE
	jr z,que_hay_alli		;889b
	inc hl			;889d
	ld (0deb9h),hl		;889e   ; la columna a la que quiere ir
	ld a,002h		;88a1
	ld (0debbh),a		;88a3   ; 2, mira a la derecha: vale para el dibujo y suma en el combate
	jr que_hay_alli		;88a6
que_hay_alli:
	ld hl,(0deb9h)		;88a8   ; la columna a la que quiere ir
	ld a,(0deb8h)		;88ab   ; la fila a la que quiere ir
	ld b,a			;88ae
	ld c,001h		;88af   ; solo mira
	call casilla_del_mapa		;88b1   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	ld (0debch),a		;88b4   ; lo que hay en la casilla a la que quiere ir
	xor a			;88b7
	ld (0debdh),a		;88b8   ; 1, no puede pasar
	ld a,(0debch)		;88bb   ; lo que hay en la casilla a la que quiere ir
	cp 020h		;88be   ; ¿vacia?
	jr z,pisa_una_calavera		;88c0
	ld a,001h		;88c2   ; no: no pasa
	ld (0debdh),a		;88c4   ; 1, no puede pasar
pisa_una_calavera:
	ld a,(0debch)		;88c7   ; lo que hay en la casilla a la que quiere ir
	cp 000h		;88ca   ; ¿una calavera?
	jp nz,hay_un_enemigo		;88cc
	ld a,000h		;88cf
	ld (0debdh),a		;88d1   ; 1, no puede pasar
	ld l,(ix+000h)		;88d4   ; su columna
	ld h,(ix+001h)		;88d7   ; su columna, la parte alta
	ld b,(ix+002h)		;88da   ; su fila
	ld c,000h		;88dd
	ld a,020h		;88df   ; vacia
	call casilla_del_mapa		;88e1   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	ld a,(ix+003h)		;88e4   ; su clase
	cp 003h		;88e7   ; los soldados la pisan sin mas...
	jp z,pinta_al_nuestro		;88e9
	cp 001h		;88ec   ; ...y la borran
	jp z,pinta_al_nuestro		;88ee
	ld hl,(0deb9h)		;88f1   ; la columna a la que quiere ir
	ld a,(0deb8h)		;88f4   ; la fila a la que quiere ir
	ld (ix+000h),l		;88f7   ; su columna
	ld (ix+001h),h		;88fa   ; su columna, la parte alta
	ld (ix+002h),a		;88fd   ; su fila
	ld hl,(0deb9h)		;8900   ; la columna a la que quiere ir
	ld a,(0deb8h)		;8903   ; la fila a la que quiere ir
	ld b,a			;8906
	ld a,004h		;8907   ; un esqueleto
	ld c,000h		;8909
	call casilla_del_mapa		;890b   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	ld a,(0dea8h)		;890e   ; cuantos quedan de los nuestros
	dec a			;8911
	ld (0dea8h),a		;8912   ; cuantos quedan de los nuestros
	ld (ix+005h),00bh		;8915   ; empieza a consumirse
	jp acaba_el_personaje		;8919
hay_un_enemigo:
	ld a,(0debch)		;891c   ; lo que hay en la casilla a la que quiere ir
	cp 0c0h		;891f   ; de C0h en adelante, enemigos
	jr c,abre_el_rey		;8921
	ld a,000h		;8923
	ld (0debdh),a		;8925   ; 1, no puede pasar
	ld (ix+005h),002h		;8928   ; a pelear
abre_el_rey:
	ld a,(ix+003h)		;892c   ; su clase
	and a			;892f   ; solo el rey
	jp nz,rompe_el_caballero		;8930
	ld a,(0debch)		;8933   ; lo que hay en la casilla a la que quiere ir
	cp 0ach		;8936   ; un arbol o una puerta
	jr c,rompe_el_caballero		;8938
	cp 0c0h		;893a
	jr nc,rompe_el_caballero		;893c
	ld hl,08fbdh		;893e   ; ruido de abrir
	call toca_un_ruido		;8941   ; toca los registros que apunta HL, hasta un FFh; en la demostracion, no
	xor a			;8944   ; los quita al pasar
	ld (0debdh),a		;8945   ; 1, no puede pasar
rompe_el_caballero:
	ld a,(ix+003h)		;8948   ; su clase
	cp 002h		;894b   ; solo los caballeros
	jr z,es_una_reja		;894d
	cp 004h		;894f
	jr z,es_una_reja		;8951
	jp no_puede		;8953
es_una_reja:
	ld a,(0debch)		;8956   ; lo que hay en la casilla a la que quiere ir
	cp 0a8h		;8959   ; ¿una reja?
	jp nz,no_puede		;895b
	xor a			;895e   ; la rompe
	ld (0debdh),a		;895f   ; 1, no puede pasar
	ld hl,08fbdh		;8962   ; ruido de abrir
	call toca_un_ruido		;8965   ; toca los registros que apunta HL, hasta un FFh; en la demostracion, no
no_puede:
	ld a,(0debdh)		;8968   ; 1, no puede pasar
	cp 001h		;896b
	jr nz,deja_la_casilla		;896d
	ld l,(ix+000h)		;896f   ; su columna
	ld h,(ix+001h)		;8972   ; su columna, la parte alta
	ld a,(ix+002h)		;8975   ; su fila
	ld (0deb8h),a		;8978   ; la fila a la que quiere ir
	ld (0deb9h),hl		;897b   ; la columna a la que quiere ir
	jp pinta_al_nuestro		;897e
deja_la_casilla:
	ld l,(ix+000h)		;8981   ; su columna
	ld h,(ix+001h)		;8984   ; su columna, la parte alta
	ld b,(ix+002h)		;8987   ; su fila
	ld c,000h		;898a
	ld a,020h		;898c   ; vacia
	call casilla_del_mapa		;898e   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	ld a,(ix+005h)		;8991   ; como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
	cp 002h		;8994
	jr nz,pinta_al_nuestro		;8996
	ld hl,(0deb9h)		;8998   ; la columna a la que quiere ir
	ld a,(0deb8h)		;899b   ; la fila a la que quiere ir
	ld (ix+000h),l		;899e   ; su columna
	ld (ix+001h),h		;89a1   ; su columna, la parte alta
	ld (ix+002h),a		;89a4   ; su fila
	jp pelea		;89a7
pinta_al_nuestro:
	ld de,00002h		;89aa   ; una postura al azar
	call azar		;89ad   ; DE = un numero al azar, menor que DE
	ld a,e			;89b0
	add a,a			;89b1
	add a,a			;89b2
	ld c,a			;89b3
	ld a,(ix+003h)		;89b4   ; su clase
	sla a		;89b7   ; dieciseis caracteres por clase
	sla a		;89b9   ; y ocho mas si mira a la derecha
	sla a		;89bb
	sla a		;89bd
	add a,c			;89bf
	ld c,a			;89c0
	ld a,(0debbh)		;89c1   ; 2, mira a la derecha: vale para el dibujo y suma en el combate
	sla a		;89c4
	sla a		;89c6
	add a,c			;89c8
	ld c,a			;89c9
	ld a,030h		;89ca   ; desde el del rey
	add a,c			;89cc
	ld c,a			;89cd
	ld hl,(0deb9h)		;89ce   ; la columna a la que quiere ir
	ld a,(0deb8h)		;89d1   ; la fila a la que quiere ir
	ld b,a			;89d4
	ld a,c			;89d5
	ld c,000h		;89d6
	call casilla_del_mapa		;89d8   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	ld hl,(0deb9h)		;89db   ; la columna a la que quiere ir
	ld a,(0deb8h)		;89de   ; la fila a la que quiere ir
	ld (ix+000h),l		;89e1   ; su columna
	ld (ix+001h),h		;89e4   ; su columna, la parte alta
	ld (ix+002h),a		;89e7   ; su fila
acaba_el_personaje:
	pop hl			;89ea
	pop de			;89eb
	pop bc			;89ec
	pop af			;89ed
	ret			;89ee
direccion_de_la_demo:		; Los mandos de la demostracion: el azar
	ld a,(ix+003h)		;89ef   ; su clase
	cp 000h		;89f2
	jr z,direccion_del_rey_en_la_demo		;89f4
	ld de,00005h		;89f6   ; las tropas: izquierda, dos de cada cinco
	call azar		;89f9   ; DE = un numero al azar, menor que DE
	ld a,e			;89fc
	cp 000h		;89fd
	jr z,demo_derecha		;89ff
	cp 001h		;8a01
	jr z,demo_arriba		;8a03
	cp 002h		;8a05
	jr z,demo_abajo		;8a07
	jr demo_izquierda		;8a09
direccion_del_rey_en_la_demo:
	ld de,00007h		;8a0b   ; el rey: izquierda, dos de cada siete
	call azar		;8a0e   ; DE = un numero al azar, menor que DE
	ld a,e			;8a11
	cp 001h		;8a12
	jr c,demo_derecha		;8a14
	cp 003h		;8a16
	jr c,demo_arriba		;8a18
	cp 005h		;8a1a
	jr c,demo_abajo		;8a1c
	jr demo_izquierda		;8a1e
demo_derecha:
	ld a,003h		;8a20
	jr demo_elegida		;8a22
demo_arriba:
	ld a,001h		;8a24
	jr demo_elegida		;8a26
demo_abajo:
	ld a,005h		;8a28
	jr demo_elegida		;8a2a
demo_izquierda:
	ld a,007h		;8a2c
demo_elegida:
	ld (0deb7h),a		;8a2e   ; hacia donde: 1, arriba; 3, derecha; 5, abajo; 7, izquierda
	jp elige_la_casilla		;8a31

; ----------------------------------------------------------------------
; ===== EL COMBATE =====
; ----------------------------------------------------------------------
pelea:
	ld de,00002h		;8a34   ; un azar de 0 a 1
	call azar		;8a37   ; DE = un numero al azar, menor que DE
	ld a,e			;8a3a
	sla a		;8a3b
	sla a		;8a3d
	add a,010h		;8a3f   ; la bola de la B, uno de los dos dibujos
	ld c,a			;8a41
	ld l,(ix+000h)		;8a42   ; su columna
	ld h,(ix+001h)		;8a45   ; su columna, la parte alta
	ld b,(ix+002h)		;8a48   ; su fila
	ld a,c			;8a4b
	ld c,000h		;8a4c
	call casilla_del_mapa		;8a4e   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	ld hl,08fc8h		;8a51   ; ruido de pelear
	call toca_un_ruido		;8a54   ; toca los registros que apunta HL, hasta un FFh; en la demostracion, no
	ld a,(ix+005h)		;8a57   ; como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
	inc a			;8a5a   ; un paso mas
	ld (ix+005h),a		;8a5b   ; como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
	cp 003h		;8a5e   ; en el primero busca al rival
	jp z,busca_al_rival		;8a60
	cp 00bh		;8a63   ; y en el noveno se decide
	jp c,acaba_el_combate		;8a65
busca_al_rival:
	ld b,032h		;8a68   ; desde el 50, los enemigos
otro_rival:
	call ficha_de		;8a6a   ; HL = la ficha del personaje B
	ld e,(hl)			;8a6d
	inc hl			;8a6e
	ld d,(hl)			;8a6f
	inc hl			;8a70
	ld c,(hl)			;8a71
	inc hl			;8a72
	inc hl			;8a73
	inc hl			;8a74
	ld a,(hl)			;8a75
	cp 000h		;8a76   ; muerto: no
	jr z,no_es_el_rival		;8a78
	ld l,(ix+000h)		;8a7a   ; su columna
	ld h,(ix+001h)		;8a7d   ; su columna, la parte alta
	ld a,(ix+002h)		;8a80   ; su fila
	cp c			;8a83   ; ¿la misma fila?
	jr nz,no_es_el_rival		;8a84
	ld a,d			;8a86
	cp h			;8a87   ; ¿y la misma columna?
	jr nz,no_es_el_rival		;8a88
	ld a,e			;8a8a
	cp l			;8a8b
	jr nz,no_es_el_rival		;8a8c
	jp echa_cuentas		;8a8e
no_es_el_rival:
	inc b			;8a91
	ld a,b			;8a92
	cp 0e7h		;8a93
	jr nz,otro_rival		;8a95
	jp acaba_el_combate		;8a97
echa_cuentas:
	ld a,b			;8a9a
	ld (0debeh),a		;8a9b   ; con que enemigo pelea
	call ficha_de		;8a9e   ; HL = la ficha del personaje B
	push hl			;8aa1
	pop iy		;8aa2
	ld (iy+005h),002h		;8aa4   ; el tambien pelea
	ld a,(ix+005h)		;8aa8   ; como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
	cp 003h		;8aab
	jp z,acaba_el_combate		;8aad
	ld a,(ix+003h)		;8ab0   ; su clase
	cp 001h		;8ab3   ; ¿un soldado?
	jr z,soldado_contra_guardia		;8ab5
	cp 003h		;8ab7   ; ¿o un soldado de oro?
	jr nz,suma_los_puntos		;8ab9
soldado_contra_guardia:
	ld a,(iy+003h)		;8abb   ; el rival: su clase
	cp 005h		;8abe   ; ¿contra un guardia?
	jr nz,suma_los_puntos		;8ac0
	ld (iy+004h),000h		;8ac2   ; ante un soldado, el guardia no vale nada
suma_los_puntos:
	ld de,0003ch		;8ac6   ; un azar de 0 a 59...
	call azar		;8ac9   ; DE = un numero al azar, menor que DE
	ld a,(0debbh)		;8acc   ; 2, mira a la derecha: vale para el dibujo y suma en el combate
	add a,e			;8acf   ; ...dos mas si mira a la derecha
	ld e,(ix+004h)		;8ad0   ; su fuerza
	add a,e			;8ad3   ; ...mas su fuerza...
	ld e,(iy+004h)		;8ad4   ; el rival: su fuerza
	sub e			;8ad7   ; ...menos la del enemigo
	jr nc,solo_el_rey		;8ad8
	xor a			;8ada   ; nunca menos de cero
solo_el_rey:
	ld (0debfh),a		;8adb   ; los puntos del combate: con 30 gana
	ld a,(ix+003h)		;8ade   ; su clase
	cp 000h		;8ae1   ; ¿es el rey?
	jr z,quien_gana		;8ae3
	ld a,(iy+003h)		;8ae5   ; el rival: su clase
	cp 000h		;8ae8   ; ¿y el otro, Ogereth?
	jr nz,quien_gana		;8aea
	xor a			;8aec   ; a Ogereth solo le gana el rey
	ld (0debfh),a		;8aed   ; los puntos del combate: con 30 gana
quien_gana:
	ld a,(0debfh)		;8af0   ; los puntos del combate: con 30 gana
	cp 01eh		;8af3   ; con 30 o mas gana
	jr c,pierde		;8af5
	ld (ix+005h),001h		;8af7   ; vuelve a andar
	ld a,(ix+006h)		;8afb   ; sus victorias
	inc a			;8afe   ; una victoria mas
	ld (ix+006h),a		;8aff   ; sus victorias
	ld a,(ix+004h)		;8b02   ; su fuerza
	inc a			;8b05   ; y un punto de fuerza
	ld (ix+004h),a		;8b06   ; su fuerza
	ld (iy+005h),000h		;8b09   ; el enemigo, muerto
	ld a,(0dea9h)		;8b0d   ; cuantos quedan de los enemigos
	dec a			;8b10
	ld (0dea9h),a		;8b11   ; cuantos quedan de los enemigos
	ld a,(ix+003h)		;8b14   ; su clase
	cp 002h		;8b17   ; ¿un caballero?
	jr nz,era_un_guardaespaldas		;8b19
	ld a,(ix+006h)		;8b1b   ; sus victorias
	cp 004h		;8b1e
	jr c,era_un_guardaespaldas		;8b20
	ld a,(ix+004h)		;8b22   ; su fuerza
	inc a			;8b25   ; en su cuarta victoria, un punto de propina
	ld (ix+004h),a		;8b26   ; su fuerza
era_un_guardaespaldas:
	ld a,(iy+003h)		;8b29   ; el rival: su clase
	cp 007h		;8b2c   ; los que salen con el encerrado no cuentan
	jr nz,era_el_encerrado		;8b2e
	ld a,(0dea9h)		;8b30   ; cuantos quedan de los enemigos
	inc a			;8b33
	ld (0dea9h),a		;8b34   ; cuantos quedan de los enemigos
era_el_encerrado:
	ld a,(iy+003h)		;8b37   ; el rival: su clase
	cp 006h		;8b3a   ; ¿el encerrado?
	jr nz,asciende		;8b3c
	ld a,(0debeh)		;8b3e   ; con que enemigo pelea
	ld b,a			;8b41
	ld c,004h		;8b42
otro_de_la_emboscada:		; Al caer el, caen los cuatro que han salido con el
	inc b			;8b44
	push bc			;8b45
	call ficha_de		;8b46   ; HL = la ficha del personaje B
	ld e,(hl)			;8b49
	inc hl			;8b4a
	ld d,(hl)			;8b4b
	inc hl			;8b4c
	ld b,(hl)			;8b4d
	inc hl			;8b4e
	inc hl			;8b4f
	inc hl			;8b50
	ld a,(hl)			;8b51
	cp 001h		;8b52   ; ¿vivo?
	jr nz,siguiente_de_la_emboscada		;8b54
	xor a			;8b56
	ld (hl),000h		;8b57
	ex de,hl			;8b59
	ld a,020h		;8b5a   ; vacia
	ld c,000h		;8b5c
	call casilla_del_mapa		;8b5e   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
siguiente_de_la_emboscada:
	pop bc			;8b61
	dec c			;8b62
	jr nz,otro_de_la_emboscada		;8b63
	jr asciende		;8b65
pierde:
	ld (ix+005h),000h		;8b67   ; muerto
	ld (iy+005h),001h		;8b6b   ; el enemigo sigue
	ld a,(0dea8h)		;8b6f   ; cuantos quedan de los nuestros
	dec a			;8b72
	ld (0dea8h),a		;8b73   ; cuantos quedan de los nuestros
asciende:
	ld l,(ix+000h)		;8b76   ; su columna
	ld h,(ix+001h)		;8b79   ; su columna, la parte alta
	ld b,(ix+002h)		;8b7c   ; su fila
	ld c,000h		;8b7f
	ld a,00ch		;8b81   ; el estallido
	call casilla_del_mapa		;8b83   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	ld a,(ix+006h)		;8b86   ; sus victorias
	cp 003h		;8b89   ; con tres victorias...
	jr c,asciende_el_caballero		;8b8b
	ld a,(ix+003h)		;8b8d   ; su clase
	cp 001h		;8b90   ; ...un soldado...
	jr nz,asciende_el_caballero		;8b92
	ld (ix+003h),003h		;8b94   ; ...pasa a ser de oro...
	ld (ix+006h),000h		;8b98   ; sus victorias
	ld a,(ix+004h)		;8b9c   ; su fuerza
	add a,008h		;8b9f   ; ...con ocho puntos mas
	ld (ix+004h),a		;8ba1   ; su fuerza
asciende_el_caballero:
	ld a,(ix+006h)		;8ba4   ; sus victorias
	cp 004h		;8ba7   ; con cuatro...
	jr c,ya_no_crece		;8ba9
	ld a,(ix+003h)		;8bab   ; su clase
	cp 002h		;8bae   ; ...un caballero...
	jr nz,ya_no_crece		;8bb0
	ld (ix+003h),004h		;8bb2   ; ...pasa a ser de oro...
	ld (ix+006h),007h		;8bb6   ; ...y empieza ya en siete victorias
	ld a,(ix+004h)		;8bba   ; su fuerza
	add a,008h		;8bbd   ; ...con ocho puntos mas
	ld (ix+004h),a		;8bbf   ; su fuerza
ya_no_crece:
	ld a,(ix+006h)		;8bc2   ; sus victorias
	cp 00bh		;8bc5   ; desde la undecima victoria...
	jr c,escribe_las_fuerzas		;8bc7
	ld a,(ix+004h)		;8bc9   ; su fuerza
	dec a			;8bcc   ; ...le quita el punto que le ha dado
	ld (ix+004h),a		;8bcd   ; su fuerza
escribe_las_fuerzas:
	ld h,017h		;8bd0   ; la suya, en la columna 23
	ld l,017h		;8bd2
	push hl			;8bd4
	ld d,000h		;8bd5
	ld e,(ix+004h)		;8bd7   ; su fuerza
	ld b,00ah		;8bda   ; por diez
	call multiplica		;8bdc   ; HL = DE por B
	ex de,hl			;8bdf
	pop hl			;8be0
	call escribe_un_numero		;8be1   ; escribe DE en tres cifras, en la fila H y la columna L
	ld h,017h		;8be4   ; la del enemigo, en la 27
	ld l,01bh		;8be6
	push hl			;8be8
	ld d,000h		;8be9
	ld e,(iy+004h)		;8beb   ; el rival: su fuerza
	ld b,00ah		;8bee
	call multiplica		;8bf0   ; HL = DE por B
	ex de,hl			;8bf3
	pop hl			;8bf4
	call escribe_un_numero		;8bf5   ; escribe DE en tres cifras, en la fila H y la columna L
	ld hl,01af6h		;8bf8   ; fila 23, columna 22
	ld a,(ix+005h)		;8bfb   ; como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
	and a			;8bfe
	ld a,018h		;8bff   ; un rombo: gana
	jr nz,signo_del_otro		;8c01
	ld a,01ah		;8c03   ; un aspa: pierde
signo_del_otro:
	call 0004dh		;8c05   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,01afah		;8c08   ; fila 23, columna 26
	ld a,(ix+005h)		;8c0b   ; como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
	and a			;8c0e
	ld a,019h		;8c0f   ; al otro, al reves
	jr nz,pinta_el_signo		;8c11
	ld a,01bh		;8c13
pinta_el_signo:
	call 0004dh		;8c15   ; BIOS WRTVRM - Writes data in VRAM
acaba_el_combate:
	jp acaba_el_personaje		;8c18
se_consume:
	ld hl,08fd3h		;8c1b   ; ruido de caer
	call toca_un_ruido		;8c1e   ; toca los registros que apunta HL, hasta un FFh; en la demostracion, no
	ld l,(ix+000h)		;8c21   ; su columna
	ld h,(ix+001h)		;8c24   ; su columna, la parte alta
	ld b,(ix+002h)		;8c27   ; su fila
	ld a,(ix+006h)		;8c2a   ; sus victorias
	srl a		;8c2d   ; dos esqueletos, alternos
	ld a,004h		;8c2f
	jr c,otro_paso_del_esqueleto		;8c31
	ld a,008h		;8c33
otro_paso_del_esqueleto:
	ld c,000h		;8c35
	call casilla_del_mapa		;8c37   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	ld a,(ix+006h)		;8c3a   ; sus victorias
	inc a			;8c3d
	ld (ix+006h),a		;8c3e   ; sus victorias
	cp 01bh		;8c41   ; veintisiete pasos
	jp c,acaba_el_personaje		;8c43
	ld a,020h		;8c46   ; vacia
	call casilla_del_mapa		;8c48   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	ld (ix+005h),000h		;8c4b   ; muerto del todo
	jp acaba_el_personaje		;8c4f

; ----------------------------------------------------------------------
; ===== UN ENEMIGO =====
; ----------------------------------------------------------------------
mueve_al_enemigo:		; mueve al enemigo B segun su clase
	push af			;8c52
	push bc			;8c53
	push de			;8c54
	push hl			;8c55
	ld a,b			;8c56
	ld (0dec0h),a		;8c57   ; a que enemigo le toca
	call ficha_de		;8c5a   ; HL = la ficha del personaje B
	push hl			;8c5d
	pop ix		;8c5e
	ld a,(ix+005h)		;8c60   ; como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
	cp 001h		;8c63   ; solo los que andan; los muertos, los que pelean y los escondidos, no
	jr z,situa_al_rey		;8c65
	ld d,002h		;8c67
	call espera		;8c69   ; espera D veces cien vueltas
	jp acaba_el_enemigo		;8c6c
situa_al_rey:
	ld l,(ix+000h)		;8c6f   ; su columna
	ld h,(ix+001h)		;8c72   ; su columna, la parte alta
	ld a,(ix+002h)		;8c75   ; su fila
	ld (0deb9h),hl		;8c78   ; la columna a la que quiere ir
	ld (0deb8h),a		;8c7b   ; la fila a la que quiere ir
	ld b,000h		;8c7e   ; el rey
	call ficha_de		;8c80   ; HL = la ficha del personaje B
	ld e,(hl)			;8c83
	inc hl			;8c84
	ld d,(hl)			;8c85
	inc hl			;8c86
	ld b,(hl)			;8c87
	inc hl			;8c88
	inc hl			;8c89
	inc hl			;8c8a
	ld a,(hl)			;8c8b
	and a			;8c8c   ; sin rey, se queda
	jp z,anda_el_enemigo		;8c8d
	ld hl,(0deb9h)		;8c90   ; la columna a la que quiere ir
	xor a			;8c93
	ex de,hl			;8c94
	sbc hl,de		;8c95
	ld a,001h		;8c97
	jr nc,L_8C9D		;8c99
	ld a,002h		;8c9b
L_8C9D:
	jr nz,en_que_fila		;8c9d
	ld a,000h		;8c9f
en_que_fila:
	ld (0dec1h),a		;8ca1   ; a que lado tiene a quien persigue: 0, en la misma columna; 1, a la derecha; 2, a la izquierda
	ld c,(ix+002h)		;8ca4   ; su fila
	ld a,b			;8ca7
	sub c			;8ca8
	ld a,001h		;8ca9
	jr nc,L_8CAF		;8cab
	ld a,002h		;8cad
L_8CAF:
	jr nz,segun_la_clase		;8caf
	ld a,000h		;8cb1
segun_la_clase:
	ld (0dec2h),a		;8cb3   ; lo mismo, en filas: 1, mas abajo; 2, mas arriba
	ld d,000h		;8cb6
	ld e,008h		;8cb8
	call azar		;8cba   ; DE = un numero al azar, menor que DE
	ld a,e			;8cbd
	ld (0dec3h),a		;8cbe   ; el azar del enemigo, de 0 a 7
	ld a,(ix+003h)		;8cc1   ; su clase
	cp 000h		;8cc4   ; Ogereth: al azar
	jp z,al_azar		;8cc6   ; Una casilla cualquiera
	cp 001h		;8cc9   ; persigue al rey
	jp z,persigue		;8ccb   ; Hacia el rey, o hacia su jefe
	cp 002h		;8cce   ; sigue a su jefe
	jp z,sigue_al_jefe		;8cd0   ; Van en grupos de cinco: el jefe es el primero
	cp 003h		;8cd3   ; va y viene
	jp z,vigila		;8cd5   ; Va y viene segun la ultima cifra de la columna del rey
	cp 004h		;8cd8   ; al azar
	jp z,al_azar		;8cda   ; Una casilla cualquiera
	cp 005h		;8cdd   ; medio azar
	jp z,guardia		;8cdf
	cp 006h		;8ce2   ; el encerrado: emboscada
	jp z,emboscada		;8ce4   ; El encerrado no se mueve; cuando el rey llega a su columna, salen sus cuatro
	cp 007h		;8ce7   ; persigue al rey
	jp z,persigue		;8ce9   ; Hacia el rey, o hacia su jefe
acaba_el_enemigo:
	pop hl			;8cec
	pop de			;8ced
	pop bc			;8cee
	pop af			;8cef
	ret			;8cf0
al_azar:		; Una casilla cualquiera
	ld a,(0dec3h)		;8cf1   ; el azar del enemigo, de 0 a 7
	cp 003h		;8cf4   ; un 3: a la derecha
	jr nz,azar_izquierda		;8cf6
	ld l,(ix+000h)		;8cf8   ; su columna
	ld h,(ix+001h)		;8cfb   ; su columna, la parte alta
	ld de,00257h		;8cfe
	rst 20h			;8d01   ; compara HL y DE
	jr z,azar_izquierda		;8d02
	ld hl,(0deb9h)		;8d04   ; la columna a la que quiere ir
	inc hl			;8d07
	ld (0deb9h),hl		;8d08   ; la columna a la que quiere ir
	jp anda_el_enemigo		;8d0b
azar_izquierda:
	ld a,(0dec3h)		;8d0e   ; el azar del enemigo, de 0 a 7
	cp 004h		;8d11   ; un 4: a la izquierda
	jr nz,azar_abajo		;8d13
	ld l,(ix+000h)		;8d15   ; su columna
	ld h,(ix+001h)		;8d18   ; su columna, la parte alta
	ld de,00000h		;8d1b
	rst 20h			;8d1e   ; compara HL y DE
	jr z,azar_abajo		;8d1f
	ld hl,(0deb9h)		;8d21   ; la columna a la que quiere ir
	dec hl			;8d24
	ld (0deb9h),hl		;8d25   ; la columna a la que quiere ir
	jp anda_el_enemigo		;8d28
azar_abajo:
	ld a,(0dec3h)		;8d2b   ; el azar del enemigo, de 0 a 7
	cp 002h		;8d2e   ; 0 o 1: abajo
	jr nc,azar_arriba		;8d30
	ld a,(0deb8h)		;8d32   ; la fila a la que quiere ir
	cp 009h		;8d35
	jr z,azar_arriba		;8d37
	ld a,(0deb8h)		;8d39   ; la fila a la que quiere ir
	inc a			;8d3c
	ld (0deb8h),a		;8d3d   ; la fila a la que quiere ir
	jp anda_el_enemigo		;8d40
azar_arriba:
	ld a,(0dec3h)		;8d43   ; el azar del enemigo, de 0 a 7
	cp 006h		;8d46   ; 6 o 7: arriba; con un 5 se queda
	jr c,azar_quieto		;8d48
	ld a,(0deb8h)		;8d4a   ; la fila a la que quiere ir
	cp 000h		;8d4d
	jr z,azar_quieto		;8d4f
	ld a,(0deb8h)		;8d51   ; la fila a la que quiere ir
	dec a			;8d54
	ld (0deb8h),a		;8d55   ; la fila a la que quiere ir
azar_quieto:
	jp anda_el_enemigo		;8d58
persigue:		; Hacia el rey, o hacia su jefe
	ld a,(0dec1h)		;8d5b   ; a que lado tiene a quien persigue: 0, en la misma columna; 1, a la derecha; 2, a la izquierda
	cp 002h		;8d5e   ; ¿lo tiene a la izquierda?
	jr nz,persigue_abajo		;8d60
	ld hl,(0deb9h)		;8d62   ; la columna a la que quiere ir
	ld de,00000h		;8d65
	rst 20h			;8d68   ; compara HL y DE
	jr z,persigue_abajo		;8d69
	ld hl,(0deb9h)		;8d6b   ; la columna a la que quiere ir
	dec hl			;8d6e
	ld (0deb9h),hl		;8d6f   ; la columna a la que quiere ir
	jp anda_el_enemigo		;8d72
persigue_abajo:
	ld a,(0dec2h)		;8d75   ; lo mismo, en filas: 1, mas abajo; 2, mas arriba
	cp 001h		;8d78   ; ¿mas abajo?
	jr z,baja		;8d7a
	ld a,(0dec3h)		;8d7c   ; el azar del enemigo, de 0 a 7
	cp 006h		;8d7f   ; o porque si, dos de cada ocho
	jr c,persigue_arriba		;8d81
baja:
	ld a,(0deb8h)		;8d83   ; la fila a la que quiere ir
	cp 009h		;8d86
	jr z,persigue_arriba		;8d88
	inc a			;8d8a
	ld (0deb8h),a		;8d8b   ; la fila a la que quiere ir
	jp anda_el_enemigo		;8d8e
persigue_arriba:
	ld a,(0dec2h)		;8d91   ; lo mismo, en filas: 1, mas abajo; 2, mas arriba
	cp 002h		;8d94   ; ¿mas arriba?
	jr z,sube		;8d96
	ld a,(0dec3h)		;8d98   ; el azar del enemigo, de 0 a 7
	cp 002h		;8d9b   ; o porque si
	jr nc,persigue_derecha		;8d9d
sube:
	ld a,(0deb8h)		;8d9f   ; la fila a la que quiere ir
	cp 000h		;8da2
	jr z,persigue_derecha		;8da4
	dec a			;8da6
	ld (0deb8h),a		;8da7   ; la fila a la que quiere ir
	jp anda_el_enemigo		;8daa
persigue_derecha:
	ld a,(0dec1h)		;8dad   ; a que lado tiene a quien persigue: 0, en la misma columna; 1, a la derecha; 2, a la izquierda
	cp 001h		;8db0   ; ¿a la derecha?
	jr nz,persigue_quieto		;8db2
	ld hl,(0deb9h)		;8db4   ; la columna a la que quiere ir
	ld de,00257h		;8db7
	rst 20h			;8dba   ; compara HL y DE
	jr z,persigue_quieto		;8dbb
	inc hl			;8dbd
	ld (0deb9h),hl		;8dbe   ; la columna a la que quiere ir
persigue_quieto:
	jp anda_el_enemigo		;8dc1
sigue_al_jefe:		; Van en grupos de cinco: el jefe es el primero
	ld a,(0dec0h)		;8dc4   ; a que enemigo le toca
	ld h,000h		;8dc7
	ld l,a			;8dc9
	ld d,005h		;8dca
	call divide		;8dcc   ; L = HL entre D; H, el resto
	sub h			;8dcf   ; su numero menos el resto: el del jefe
	ld b,a			;8dd0
	call ficha_de		;8dd1   ; HL = la ficha del personaje B
	push hl			;8dd4
	pop iy		;8dd5
	ld a,(iy+005h)		;8dd7   ; el otro: como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
	cp 000h		;8dda   ; jefe muerto: a por el rey
	jr z,medio_azar		;8ddc
	ld l,(iy+000h)		;8dde   ; el otro: su columna
	ld h,(iy+001h)		;8de1   ; el otro: su columna, la parte alta
	ld b,(iy+002h)		;8de4   ; el otro: su fila
	ld e,(ix+000h)		;8de7   ; su columna
	ld d,(ix+001h)		;8dea   ; su columna, la parte alta
	ld c,(ix+002h)		;8ded   ; su fila
	xor a			;8df0
	sbc hl,de		;8df1
	ld a,001h		;8df3
	jr nc,L_8DF9		;8df5
	ld a,002h		;8df7
L_8DF9:
	jr nz,fila_del_jefe		;8df9
	ld a,000h		;8dfb
fila_del_jefe:
	ld (0dec1h),a		;8dfd   ; a que lado tiene a quien persigue: 0, en la misma columna; 1, a la derecha; 2, a la izquierda
	ld a,b			;8e00
	sub c			;8e01
	ld a,001h		;8e02
	jr nc,L_8E08		;8e04
	ld a,002h		;8e06
L_8E08:
	jr nz,apunta_la_fila		;8e08
	ld a,000h		;8e0a
apunta_la_fila:
	ld (0dec2h),a		;8e0c   ; lo mismo, en filas: 1, mas abajo; 2, mas arriba
medio_azar:
	ld a,(0dec3h)		;8e0f   ; el azar del enemigo, de 0 a 7
	srl a		;8e12   ; la mitad de las veces, al azar
	jp c,al_azar		;8e14   ; Una casilla cualquiera
	jp persigue		;8e17   ; Hacia el rey, o hacia su jefe
vigila:		; Va y viene segun la ultima cifra de la columna del rey
	ld a,(0deb5h)		;8e1a   ; la ultima cifra de la columna del rey
	cp 005h		;8e1d   ; de 0 a 4...
	jr nc,vigila_izquierda		;8e1f
	ld l,(ix+000h)		;8e21   ; su columna
	ld h,(ix+001h)		;8e24   ; su columna, la parte alta
	ld de,00257h		;8e27
	rst 20h			;8e2a   ; compara HL y DE
	jr z,vigila_izquierda		;8e2b
	inc hl			;8e2d   ; ...a la derecha
	ld (0deb9h),hl		;8e2e   ; la columna a la que quiere ir
	jp anda_el_enemigo		;8e31
vigila_izquierda:
	ld a,(0deb5h)		;8e34   ; la ultima cifra de la columna del rey
	cp 007h		;8e37   ; de 7 a 9...
	jr c,vigila_persigue		;8e39
	ld l,(ix+000h)		;8e3b   ; su columna
	ld h,(ix+001h)		;8e3e   ; su columna, la parte alta
	ld de,00000h		;8e41
	rst 20h			;8e44   ; compara HL y DE
	jr z,vigila_persigue		;8e45
	dec hl			;8e47   ; ...a la izquierda
	ld (0deb9h),hl		;8e48   ; la columna a la que quiere ir
	jp anda_el_enemigo		;8e4b
vigila_persigue:
	jp persigue		;8e4e   ; Hacia el rey, o hacia su jefe
guardia:
	ld de,00002h		;8e51   ; un azar de 0 a 1
	call azar		;8e54   ; DE = un numero al azar, menor que DE
	ld a,e			;8e57
	cp 001h		;8e58   ; mitad persigue, mitad azar
	jp z,medio_azar		;8e5a
	jp al_azar		;8e5d   ; Una casilla cualquiera
emboscada:		; El encerrado no se mueve; cuando el rey llega a su columna, salen sus cuatro
	ld b,000h		;8e60
	call ficha_de		;8e62   ; HL = la ficha del personaje B
	push hl			;8e65
	pop iy		;8e66
	ld l,(ix+000h)		;8e68   ; su columna
	ld h,(ix+001h)		;8e6b   ; su columna, la parte alta
	ld e,(iy+000h)		;8e6e   ; el otro: su columna
	ld d,(iy+001h)		;8e71   ; el otro: su columna, la parte alta
	rst 20h			;8e74   ; compara HL y DE
	jp nz,anda_el_enemigo		;8e75
	ld a,(0dec0h)		;8e78   ; a que enemigo le toca
	ld e,a			;8e7b
	ld c,004h		;8e7c
despierta_a_otro:
	ld a,e			;8e7e
	add a,c			;8e7f
	ld b,a			;8e80
	call ficha_de		;8e81   ; HL = la ficha del personaje B
	push hl			;8e84
	pop iy		;8e85
	ld a,(iy+005h)		;8e87   ; el otro: como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
	cp 000h		;8e8a
	jr nz,siguiente_escondido		;8e8c
	ld (iy+005h),001h		;8e8e   ; el otro: como esta: 0, muerto; 1, anda; de 2 a 10, pelea; de 11 en adelante, se consume
siguiente_escondido:
	dec c			;8e92
	jr nz,despierta_a_otro		;8e93
	jp anda_el_enemigo		;8e95
anda_el_enemigo:
	ld hl,(0deb9h)		;8e98   ; la columna a la que quiere ir
	ld a,(0deb8h)		;8e9b   ; la fila a la que quiere ir
	ld b,a			;8e9e
	ld c,001h		;8e9f
	call casilla_del_mapa		;8ea1   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	cp 020h		;8ea4   ; solo pisa casillas vacias: nunca ataca
	jr z,pinta_al_enemigo		;8ea6
	ld l,(ix+000h)		;8ea8   ; su columna
	ld h,(ix+001h)		;8eab   ; su columna, la parte alta
	ld a,(ix+002h)		;8eae   ; su fila
	ld (0deb9h),hl		;8eb1   ; la columna a la que quiere ir
	ld (0deb8h),a		;8eb4   ; la fila a la que quiere ir
pinta_al_enemigo:
	ld l,(ix+000h)		;8eb7   ; su columna
	ld h,(ix+001h)		;8eba   ; su columna, la parte alta
	ld b,(ix+002h)		;8ebd   ; su fila
	ld c,000h		;8ec0
	ld a,020h		;8ec2   ; vacia
	call casilla_del_mapa		;8ec4   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	ld de,00002h		;8ec7   ; un azar de 0 a 1
	call azar		;8eca   ; DE = un numero al azar, menor que DE
	ld a,e			;8ecd
	sla a		;8ece
	sla a		;8ed0
	add a,0c0h		;8ed2   ; desde el de Ogereth
	ld c,a			;8ed4
	ld a,(ix+003h)		;8ed5   ; su clase
	sla a		;8ed8   ; ocho caracteres por clase
	sla a		;8eda
	sla a		;8edc
	add a,c			;8ede
	ld c,a			;8edf
	ld hl,(0deb9h)		;8ee0   ; la columna a la que quiere ir
	ld a,(0deb8h)		;8ee3   ; la fila a la que quiere ir
	ld (ix+000h),l		;8ee6   ; su columna
	ld (ix+001h),h		;8ee9   ; su columna, la parte alta
	ld (ix+002h),a		;8eec   ; su fila
	ld b,a			;8eef
	ld a,c			;8ef0
	ld c,000h		;8ef1
	call casilla_del_mapa		;8ef3   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	jp acaba_el_enemigo		;8ef6

; ----------------------------------------------------------------------
; ===== LOS MARCADORES =====
; ----------------------------------------------------------------------
casilla_de_la_pantalla:		; HL: la direccion de la fila H, columna L
	push af			;8ef9
	push de			;8efa
	ld d,000h		;8efb
	srl h		;8efd   ; H y D, juntos, tres sitios a la derecha: la fila por 32
	rr d		;8eff
	srl h		;8f01
	rr d		;8f03
	srl h		;8f05
	rr d		;8f07
	ld a,l			;8f09
	or d			;8f0a   ; mas la columna
	ld l,a			;8f0b
	ld de,01800h		;8f0c   ; la tabla de nombres
	add hl,de			;8f0f
	pop de			;8f10
	pop af			;8f11
	ret			;8f12
escribe_un_numero:		; escribe DE en tres cifras, en la fila H y la columna L
	call casilla_de_la_pantalla		;8f13   ; HL: la direccion de la fila H, columna L
	call saca_las_cifras		;8f16   ; parte DE en tres cifras, sin ceros delante
	ld de,0dec4h		;8f19   ; las tres cifras del numero que se escribe
	ld b,003h		;8f1c
otra_cifra:
	ld a,(de)			;8f1e
	call 0004dh		;8f1f   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8f22
	inc de			;8f23
	djnz otra_cifra		;8f24
	ret			;8f26
saca_las_cifras:		; parte DE en tres cifras, sin ceros delante
	push ix		;8f27
	push hl			;8f29
	ld ix,0dec4h		;8f2a   ; las tres cifras del numero que se escribe
	ex de,hl			;8f2e
	ld d,064h		;8f2f   ; las centenas
	call divide		;8f31   ; L = HL entre D; H, el resto
	ld a,l			;8f34
	add a,024h		;8f35   ; el caracter del 0
	ld (ix+000h),a		;8f37   ; la primera cifra
	ld l,h			;8f3a
	ld h,000h		;8f3b
	ld d,00ah		;8f3d   ; las decenas
	call divide		;8f3f   ; L = HL entre D; H, el resto
	ld a,l			;8f42
	add a,024h		;8f43
	ld (ix+001h),a		;8f45   ; la segunda
	ld a,h			;8f48
	add a,024h		;8f49   ; las unidades
	ld (ix+002h),a		;8f4b   ; la tercera
	ld a,(ix+000h)		;8f4e   ; la primera cifra
	cp 024h		;8f51
	jr nz,cifras_hechas		;8f53
	ld (ix+000h),020h		;8f55   ; un blanco
	ld a,(ix+001h)		;8f59   ; la segunda
	cp 024h		;8f5c
	jr nz,cifras_hechas		;8f5e
	ld (ix+001h),020h		;8f60   ; la segunda
cifras_hechas:
	pop hl			;8f64
	pop ix		;8f65
	ret			;8f67
marcadores:		; escribe los enemigos, los nuestros, la columna del rey y su fuerza
	ld a,(0dea9h)		;8f68   ; cuantos quedan de los enemigos
	ld e,a			;8f6b
	ld d,000h		;8f6c
	ld h,000h		;8f6e
	ld l,004h		;8f70
	call escribe_un_numero		;8f72   ; escribe DE en tres cifras, en la fila H y la columna L
	ld a,(0dea8h)		;8f75   ; cuantos quedan de los nuestros
	ld e,a			;8f78
	ld d,000h		;8f79
	ld h,000h		;8f7b
	ld l,00bh		;8f7d
	call escribe_un_numero		;8f7f   ; escribe DE en tres cifras, en la fila H y la columna L
	ld hl,(0d778h)		;8f82   ; las fichas de los 230 personajes, de ocho bytes; la primera, la del rey
	ex de,hl			;8f85
	ld h,017h		;8f86
	ld l,00ah		;8f88
	call escribe_un_numero		;8f8a   ; escribe DE en tres cifras, en la fila H y la columna L
	ld a,(0d77ch)		;8f8d   ; la fuerza del rey
	ld e,a			;8f90
	ld d,000h		;8f91
	ld b,00ah		;8f93   ; por diez
	call multiplica		;8f95   ; HL = DE por B
	ex de,hl			;8f98
	ld h,017h		;8f99
	ld l,011h		;8f9b
	call escribe_un_numero		;8f9d   ; escribe DE en tres cifras, en la fila H y la columna L
	ret			;8fa0
toca_un_ruido:		; toca los registros que apunta HL, hasta un FFh; en la demostracion, no
	push af			;8fa1
	push bc			;8fa2
	push de			;8fa3
	push hl			;8fa4
	ld a,(0deafh)		;8fa5   ; 1, es la demostracion
	and a			;8fa8
	jr nz,L_8FB8		;8fa9
otro_registro:
	ld a,(hl)			;8fab
	cp 0ffh		;8fac
	jr z,L_8FB8		;8fae
	inc hl			;8fb0
	ld e,(hl)			;8fb1
	inc hl			;8fb2
	call 00093h		;8fb3   ; BIOS WRTPSG - Writes data to PSG-register
	jr otro_registro		;8fb6
L_8FB8:
	pop hl			;8fb8
	pop de			;8fb9
	pop bc			;8fba
	pop af			;8fbb
	ret			;8fbc

; ----------------------------------------------------------------------
; DATOS ruido_de_abrir: Al romper una reja o abrir un paso
;   0x8fbd..0x8fc8  (11 bytes)
DATA_ruido_de_abrir:
	defb 006h,014h,00ah,00dh,007h,09ch,008h,00fh,009h,00fh,0ffh	; 8fbd  ...........

; ----------------------------------------------------------------------
; DATOS ruido_de_pelear: En cada paso de un combate
;   0x8fc8..0x8fd3  (11 bytes)
DATA_ruido_de_pelear:
	defb 006h,014h,007h,09ch,00ah,00dh,009h,00fh,008h,00fh,0ffh	; 8fc8  ...........

; ----------------------------------------------------------------------
; DATOS ruido_de_caer: Al consumirse el que pisa una calavera
;   0x8fd3..0x8fdc  (9 bytes)
DATA_ruido_de_caer:
	defb 006h,00ah,00ah,00dh,007h,09ch,008h,00fh,0ffh	; 8fd3  .........

; ----------------------------------------------------------------------
; DATOS ruido_sin_uso_1: Un ruido con envolvente que nadie toca
;   0x8fdc..0x8feb  (15 bytes)
DATA_ruido_sin_uso_1:
	defb 006h,00ah,00ah,010h,00bh,078h,00ch,001h,007h,09fh,00dh,00eh,008h,00fh,0ffh	; 8fdc  .....x.........

; ----------------------------------------------------------------------
; DATOS ruido_sin_uso_2: Un tono grave con envolvente que nadie toca
;   0x8feb..0x8ffa  (15 bytes)
DATA_ruido_sin_uso_2:
	defb 004h,0ddh,005h,001h,00bh,078h,00ch,002h,00dh,00eh,00ah,010h,007h,0bbh,0ffh	; 8feb  .....x.........

; ----------------------------------------------------------------------
; DATOS relleno_2: FFh y 00h alternados
;   0x8ffa..0x9000  (6 bytes)
DATA_relleno_2:
	defb 0ffh,000h,0ffh,000h,0ffh,000h	; 8ffa

; ======================================================================
; CODIGO 0x9000..0x912e  (302 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA MUSICA Y LOS CARACTERES =====
; ----------------------------------------------------------------------
engancha_la_musica:		; pone la musica en la interrupcion, callada
	ld de,cada_interrupcion		;9000
	ld hl,0fd9fh		;9003   ; el gancho de la interrupcion
	ld (hl),0cdh		;9006   ; un CALL
	inc hl			;9008
	ld (hl),e			;9009
	inc hl			;900a
	ld (hl),d			;900b
	xor a			;900c
	ld (0d774h),a		;900d   ; la musica: cuantas interrupciones lleva la nota
	ld (0d775h),a		;9010   ; la musica: 0, callada; 1, en bucle; 2, una vez
	ld hl,0912eh		;9013   ; musica de la partida
	ld (0d776h),hl		;9016   ; la musica: por que nota va
	ret			;9019
carga_los_caracteres:		; carga los 256 caracteres y sus colores, en los tres tercios
	ld hl,0b000h		;901a   ; dibujos de los caracteres
	ld de,00000h		;901d
	ld bc,00800h		;9020
	call 0005ch		;9023   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0b000h		;9026   ; dibujos de los caracteres
	ld de,00800h		;9029
	ld bc,00800h		;902c
	call 0005ch		;902f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0b000h		;9032   ; dibujos de los caracteres
	ld de,01000h		;9035
	ld bc,00800h		;9038
	call 0005ch		;903b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0b800h		;903e   ; colores de los caracteres
	ld de,02000h		;9041
	ld bc,00800h		;9044
	call 0005ch		;9047   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0b800h		;904a   ; colores de los caracteres
	ld de,02800h		;904d
	ld bc,00800h		;9050
	call 0005ch		;9053   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0b800h		;9056   ; colores de los caracteres
	ld de,03000h		;9059
	ld bc,00800h		;905c
	call 0005ch		;905f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,01800h		;9062   ; fila 0, columna 0
	ld a,01ch		;9065   ; todo, del color del marco
	ld bc,00300h		;9067
	call 00056h		;906a   ; BIOS FILVRM - Fills VRAM with value
	ret			;906d
monta_el_mapa:		; monta el mapa entero: lo fijo de tablas, lo demas al azar
	call vacia_el_mapa		;906e   ; pone las 6000 casillas a 20h, vacias
	call siembra_calaveras		;9071   ; 50 calaveras por vuelta, desde la segunda, en cualquier sitio
	call siembra_flores		;9074   ; 40 matas violeta entre las columnas 300 y 399
	call siembra_rocas		;9077   ; 40 rocas entre las columnas 300 y 399
	call siembra_ladrillos		;907a   ; 80 ladrillos entre las columnas 200 y 299
	call siembra_cactus_1		;907d   ; 40 cactus entre las columnas 100 y 199
	call siembra_cactus_2		;9080   ; otros 40 cactus en el mismo tramo
	call siembra_lomas		;9083   ; 20 lomas entre las columnas 76 y 99, delante del castillo
	call siembra_matas_1		;9086   ; 20 matas verdes entre las columnas 500 y 589
	call siembra_matas_2		;9089   ; 10 matas claras en el mismo tramo
	call planta_arboles		;908c   ; 20 arboles de 2x2 entre las columnas 410 y 483
	call levanta_cerros		;908f   ; pone los cerros, unos abajo y otros arriba, por todo el mapa
	call levanta_el_castillo		;9092   ; llena de ladrillo las columnas de 0 a 69 y vacia los pasillos
	call levanta_las_carceles		;9095   ; cinco carceles, cada cien columnas, con cinco soldados dentro
	call cierra_los_tramos		;9098   ; cinco barreras de arriba abajo, en las columnas 99, 199, 299, 399 y 499
	ret			;909b
toca_la_pieza:		; pone la pieza de HL: B, lo que dura una nota; C, 1, en bucle
	ld (0deach),hl		;909c   ; la musica: donde empieza la pieza
	ld (0d776h),hl		;909f   ; la musica: por que nota va
	ld a,c			;90a2
	ld (0d775h),a		;90a3   ; la musica: 0, callada; 1, en bucle; 2, una vez
	ld a,b			;90a6
	ld (0deaeh),a		;90a7   ; la musica: cuantas interrupciones dura una nota
	ld a,007h		;90aa   ; que voces suenan, y cual lleva ruido
	ld e,0bch		;90ac   ; solo las voces A y B
	call 00093h		;90ae   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,008h		;90b1   ; volumen de la voz A
	ld e,000h		;90b3
	call 00093h		;90b5   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,009h		;90b8   ; volumen de la voz B
	ld e,000h		;90ba
	call 00093h		;90bc   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;90bf
cada_interrupcion:		; La musica
	ld a,(0d775h)		;90c0   ; la musica: 0, callada; 1, en bucle; 2, una vez
	and a			;90c3   ; callada
	ret z			;90c4
	ld a,(0d774h)		;90c5   ; la musica: cuantas interrupciones lleva la nota
	inc a			;90c8
	ld hl,0deaeh		;90c9   ; la musica: cuantas interrupciones dura una nota
	cp (hl)			;90cc   ; la musica: cuantas interrupciones dura una nota
	jr nz,guarda_la_cuenta		;90cd
	xor a			;90cf
guarda_la_cuenta:
	ld (0d774h),a		;90d0   ; la musica: cuantas interrupciones lleva la nota
	ret nz			;90d3   ; aun dura la nota
	ld hl,(0d776h)		;90d4   ; la musica: por que nota va
	ld a,(hl)			;90d7
	cp 0ffh		;90d8   ; ¿se acaba?
	jr nz,otra_nota		;90da
	ld a,(0d775h)		;90dc   ; la musica: 0, callada; 1, en bucle; 2, una vez
	cp 001h		;90df   ; ¿en bucle?
	jr z,desde_el_principio		;90e1
	xor a			;90e3
	ld (0d775h),a		;90e4   ; la musica: 0, callada; 1, en bucle; 2, una vez
	ld a,008h		;90e7   ; volumen de la voz A
	ld e,000h		;90e9   ; calla
	call 00093h		;90eb   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,009h		;90ee   ; volumen de la voz B
	ld e,000h		;90f0
	call 00093h		;90f2   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;90f5
desde_el_principio:
	ld hl,(0deach)		;90f6   ; la musica: donde empieza la pieza
otra_nota:		; Cuatro bytes: el tono de las dos voces
	ld a,001h		;90f9   ; tono de la voz A, parte gruesa
	ld e,(hl)			;90fb
	call 00093h		;90fc   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;90ff
	ld a,000h		;9100   ; tono de la voz A, parte fina
	ld e,(hl)			;9102
	call 00093h		;9103   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;9106
	ld a,003h		;9107   ; tono de la voz B, parte gruesa
	ld e,(hl)			;9109
	call 00093h		;910a   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;910d
	ld a,002h		;910e   ; tono de la voz B, parte fina
	ld e,(hl)			;9110
	call 00093h		;9111   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;9114
	ld (0d776h),hl		;9115   ; la musica: por que nota va
	ld a,008h		;9118   ; volumen de la voz A
	ld e,00fh		;911a   ; a todo volumen
	call 00093h		;911c   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,009h		;911f   ; volumen de la voz B
	ld e,00fh		;9121
	call 00093h		;9123   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,0bch		;9126
	ld a,007h		;9128   ; que voces suenan, y cual lleva ruido
	call 00093h		;912a   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;912d

; ----------------------------------------------------------------------
; DATOS musica_de_la_partida: Notas a dos voces, de cuatro bytes; acaba en FFh
;   FFh
;   0x912e..0x9230  (258 bytes)
DATA_musica_de_la_partida:
	defb 002h,07dh,001h,01ch,002h,0cbh,000h,0eeh,003h,053h,000h,0d4h,003h,053h,000h,0d4h	; 912e  .}.......S...S..
	defb 002h,07dh,001h,01ch,002h,0cbh,000h,0eeh,003h,053h,000h,0d4h,003h,053h,000h,0d4h	; 913e  .}.......S...S..
	defb 003h,053h,001h,01ch,002h,0cbh,000h,0eeh,003h,0bah,000h,0fdh,003h,0bah,000h,0fdh	; 914e  .S..............
	defb 002h,0f6h,001h,03eh,002h,0f6h,001h,03eh,000h,000h,000h,000h,000h,000h,000h,000h	; 915e  ...>...>........
	defb 002h,07dh,001h,01ch,002h,0cbh,000h,0eeh,003h,053h,000h,0d4h,003h,053h,000h,0d4h	; 916e  .}.......S...S..
	defb 002h,07dh,001h,01ch,002h,0cbh,000h,0eeh,003h,053h,000h,0d4h,003h,053h,000h,0d4h	; 917e  .}.......S...S..
	defb 003h,053h,001h,01ch,002h,0cbh,000h,0eeh,002h,0f6h,000h,0fdh,002h,0f6h,000h,0fdh	; 918e  .S..............
	defb 002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,000h,000h,000h,000h,000h,000h,000h,000h	; 919e  .}...}..........
	defb 002h,038h,001h,01ch,002h,0cbh,000h,0eeh,002h,038h,000h,0bdh,002h,038h,000h,0bdh	; 91ae  .8.......8...8..
	defb 002h,038h,001h,01ch,002h,0cbh,000h,0eeh,002h,038h,000h,0bdh,002h,038h,000h,0bdh	; 91be  .8.......8...8..
	defb 002h,038h,001h,01ch,002h,0cbh,000h,0eeh,001h,0fah,000h,0a9h,001h,0fah,000h,0a9h	; 91ce  .8..............
	defb 001h,0fah,000h,0a9h,001h,0fah,000h,0a9h,000h,000h,000h,000h,000h,000h,000h,000h	; 91de  ................
	defb 003h,053h,000h,0bdh,003h,053h,000h,0bdh,002h,0f6h,000h,0d4h,002h,0f6h,000h,0d4h	; 91ee  .S...S..........
	defb 002h,0cbh,000h,0eeh,002h,0cbh,000h,0eeh,002h,07dh,000h,0fdh,002h,07dh,000h,0fdh	; 91fe  .........}...}..
	defb 002h,038h,000h,0bdh,002h,07dh,000h,0d4h,002h,0cbh,000h,0eeh,002h,0f6h,000h,0fdh	; 920e  .8...}..........
	defb 003h,053h,001h,01ch,003h,053h,001h,01ch,000h,000h,000h,000h,000h,000h,000h,000h	; 921e  .S...S..........
	defb 0ffh,0ffh	; 922e

; ----------------------------------------------------------------------
; DATOS musica_del_titulo: Notas a dos voces
;   0x9230..0x9292  (98 bytes)
DATA_musica_del_titulo:
	defb 003h,0bah,001h,03eh,002h,07dh,000h,0d4h,002h,0cbh,000h,0eeh,003h,053h,001h,01ch	; 9230  ...>.}.......S..
	defb 002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h	; 9240  .}...}...}...}..
	defb 003h,0bah,001h,03eh,003h,0bah,001h,03eh,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h	; 9250  ...>...>.}...}..
	defb 002h,0cbh,000h,0eeh,002h,0cbh,000h,0eeh,003h,053h,001h,01ch,003h,053h,001h,01ch	; 9260  .........S...S..
	defb 002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h	; 9270  .}...}...}...}..
	defb 002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h	; 9280  .}...}...}...}..
	defb 0ffh,0ffh	; 9290

; ----------------------------------------------------------------------
; DATOS musica_de_ganar: Notas a dos voces
;   0x9292..0x9334  (162 bytes)
DATA_musica_de_ganar:
	defb 003h,0bah,001h,03eh,002h,07dh,000h,0d4h,002h,0cbh,000h,0eeh,003h,053h,001h,01ch	; 9292  ...>.}.......S..
	defb 002h,0cbh,000h,0eeh,003h,053h,001h,01ch,002h,0f6h,000h,0fdh,002h,0f6h,000h,0fdh	; 92a2  .....S..........
	defb 003h,0bah,001h,03eh,002h,07dh,000h,0d4h,002h,0cbh,000h,0eeh,003h,053h,001h,01ch	; 92b2  ...>.}.......S..
	defb 002h,0cbh,000h,0eeh,003h,053h,001h,01ch,002h,0f6h,000h,0fdh,002h,0f6h,000h,0fdh	; 92c2  .....S..........
	defb 003h,0bah,001h,03eh,002h,07dh,000h,0d4h,002h,0cbh,000h,0eeh,003h,053h,001h,01ch	; 92d2  ...>.}.......S..
	defb 002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h	; 92e2  .}...}...}...}..
	defb 003h,0bah,001h,03eh,003h,0bah,001h,03eh,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h	; 92f2  ...>...>.}...}..
	defb 002h,0cbh,000h,0eeh,002h,0cbh,000h,0eeh,003h,053h,001h,01ch,003h,053h,001h,01ch	; 9302  .........S...S..
	defb 002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h	; 9312  .}...}...}...}..
	defb 002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h,002h,07dh,000h,0d4h	; 9322  .}...}...}...}..
	defb 0ffh,0ffh	; 9332

; ----------------------------------------------------------------------
; DATOS musica_de_perder: Notas a dos voces
;   0x9334..0x93b6  (130 bytes)
DATA_musica_de_perder:
	defb 003h,053h,004h,0fah,002h,038h,005h,096h,002h,07dh,004h,0fah,002h,0cbh,005h,096h	; 9334  .S...8...}......
	defb 003h,053h,004h,0fah,002h,038h,005h,096h,002h,07dh,004h,0fah,002h,0cbh,005h,096h	; 9344  .S...8...}......
	defb 003h,053h,004h,0fah,002h,038h,005h,096h,002h,07dh,004h,0fah,002h,0cbh,005h,096h	; 9354  .S...8...}......
	defb 002h,0f6h,004h,0fah,003h,053h,005h,096h,002h,0f6h,004h,0fah,002h,0f6h,005h,096h	; 9364  .....S..........
	defb 003h,053h,004h,0fah,002h,038h,005h,096h,002h,07dh,004h,0fah,002h,0cbh,005h,096h	; 9374  .S...8...}......
	defb 003h,053h,004h,0fah,002h,038h,005h,096h,002h,07dh,004h,0fah,002h,0cbh,005h,096h	; 9384  .S...8...}......
	defb 003h,053h,004h,0fah,002h,038h,005h,096h,002h,07dh,004h,0fah,002h,0cbh,005h,096h	; 9394  .S...8...}......
	defb 002h,0f6h,004h,0fah,002h,0f6h,005h,096h,003h,053h,004h,0fah,003h,053h,005h,096h	; 93a4  .........S...S..
	defb 0ffh,0ffh	; 93b4

; ======================================================================
; CODIGO 0x93b6..0x9781  (971 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS CUENTAS =====
; ----------------------------------------------------------------------
multiplica:		; HL = DE por B
	push bc			;93b6
	push de			;93b7
	ld hl,00000h		;93b8   ; en los dibujos de los caracteres, tercio 1
otro_bit:
	srl b		;93bb
	jr nc,dobla		;93bd
	add hl,de			;93bf
dobla:
	jr z,multiplicado		;93c0
	ex de,hl			;93c2
	add hl,hl			;93c3
	ex de,hl			;93c4
	jr otro_bit		;93c5
multiplicado:
	pop de			;93c7
	pop bc			;93c8
	ret			;93c9
divide:		; L = HL entre D; H, el resto
	push af			;93ca
	push bc			;93cb
	push de			;93cc
	ld e,000h		;93cd
	ld b,008h		;93cf
otro_paso_de_dividir:
	add hl,hl			;93d1
	ld a,h			;93d2
	sub d			;93d3
	jr c,no_cabe		;93d4
	ld h,a			;93d6
	inc l			;93d7   ; un uno en el cociente
no_cabe:
	djnz otro_paso_de_dividir		;93d8
	pop de			;93da
	pop bc			;93db
	pop af			;93dc
	ret			;93dd
azar:		; DE = un numero al azar, menor que DE
	push af			;93de
	push bc			;93df
	push hl			;93e0
	ex de,hl			;93e1
	push de			;93e2
	ld de,(0c000h)		;93e3   ; la semilla del azar
	ld a,r		;93e7   ; el contador de instrucciones de la CPU
	xor d			;93e9
	rrc a		;93ea
	rrc a		;93ec
	ld (0c001h),a		;93ee   ; la semilla del azar
	rrc a		;93f1
	ld d,a			;93f3
	ld a,r		;93f4
	xor e			;93f6
	rlc a		;93f7
	ld (0c000h),a		;93f9   ; la semilla del azar
	rlc a		;93fc
	ld e,d			;93fe
	ld d,a			;93ff
	ex de,hl			;9400
	call resto		;9401   ; DE = el resto de HL entre DE
	ex de,hl			;9404
	pop de			;9405
	ex de,hl			;9406
	pop hl			;9407
	pop bc			;9408
	pop af			;9409
	ret			;940a
resto:		; DE = el resto de HL entre DE
	push bc			;940b
	ld b,d			;940c
	ld c,e			;940d
	ld de,00000h		;940e
	ld a,010h		;9411
otro_bit_del_resto:
	add hl,hl			;9413
	ex de,hl			;9414
	adc hl,hl		;9415
	sbc hl,bc		;9417
	jr c,$+4		;9419   ; salta al 09h de dentro del CP: ADD HL,BC, que repone
	inc e			;941b
	cp 009h		;941c   ; se come el ADD HL,BC
	ex de,hl			;941e
	dec a			;941f
	jr nz,otro_bit_del_resto		;9420
	pop bc			;9422
	ret			;9423
ficha_de:		; HL = la ficha del personaje B
	push de			;9424
	ld de,0d778h		;9425   ; las fichas de los 230 personajes, de ocho bytes; la primera, la del rey
	ld l,b			;9428
	ld h,000h		;9429
	add hl,hl			;942b   ; por ocho
	add hl,hl			;942c
	add hl,hl			;942d
	add hl,de			;942e
	pop de			;942f
	ret			;9430
casilla_del_mapa:		; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	push bc			;9431
	push de			;9432
	push hl			;9433
	push af			;9434
	push hl			;9435
	ld de,00258h		;9436   ; 600 casillas por fila
	call multiplica		;9439   ; HL = DE por B
	ex de,hl			;943c
	pop hl			;943d
	add hl,de			;943e
	ld de,0c002h		;943f   ; el mapa: 10 filas de 600 casillas
	add hl,de			;9442
	ld a,c			;9443
	and a			;9444
	jr z,escribe_la_casilla		;9445
	pop af			;9447
	ld a,(hl)			;9448
	jr casilla_hecha		;9449
escribe_la_casilla:
	pop af			;944b
	ld (hl),a			;944c
casilla_hecha:
	pop hl			;944d
	pop de			;944e
	pop bc			;944f
	ret			;9450
pinta_el_mapa:		; pinta las 16 columnas que se ven
	push af			;9451
	push bc			;9452
	push de			;9453
	push hl			;9454
	ld de,0c002h		;9455   ; el mapa: 10 filas de 600 casillas
	ld hl,01840h		;9458   ; fila 2, columna 0
	ld c,010h		;945b   ; 16 columnas
otra_columna:
	push hl			;945d
	push de			;945e
	push hl			;945f
	ld hl,(0d772h)		;9460   ; la primera columna que se ve
	add hl,de			;9463
	ex de,hl			;9464
	pop hl			;9465
	push bc			;9466
	ld b,00ah		;9467   ; 10 filas
otra_casilla:
	push bc			;9469
	push hl			;946a
	ld a,(de)			;946b   ; lo que hay en el mapa
	ld b,a			;946c
	call 0004dh		;946d   ; BIOS WRTVRM - Writes data in VRAM
	inc b			;9470   ; cuatro caracteres seguidos por casilla
	ld a,b			;9471
	inc hl			;9472
	call 0004dh		;9473   ; BIOS WRTVRM - Writes data in VRAM
	push de			;9476
	ld de,0001fh		;9477
	add hl,de			;947a
	pop de			;947b
	inc b			;947c
	ld a,b			;947d
	call 0004dh		;947e   ; BIOS WRTVRM - Writes data in VRAM
	inc b			;9481
	ld a,b			;9482
	inc hl			;9483
	call 0004dh		;9484   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;9487
	push de			;9488
	ld de,00040h		;9489   ; dos filas de la pantalla mas abajo
	add hl,de			;948c
	pop de			;948d
	pop bc			;948e
	push hl			;948f
	ld hl,00258h		;9490   ; la fila siguiente del mapa
	add hl,de			;9493
	ex de,hl			;9494
	pop hl			;9495
	dec b			;9496
	jr nz,otra_casilla		;9497
	pop bc			;9499
	pop de			;949a
	inc de			;949b
	pop hl			;949c
	inc hl			;949d
	inc hl			;949e
	dec c			;949f
	jr nz,otra_columna		;94a0
	pop hl			;94a2
	pop de			;94a3
	pop bc			;94a4
	pop af			;94a5
	ret			;94a6
espera:		; espera D veces cien vueltas
	push af			;94a7
	push bc			;94a8
otra_centena:
	ld bc,00064h		;94a9
otra_vuelta_de_espera:
	dec bc			;94ac   ; cien vueltas
	ld a,b			;94ad
	or c			;94ae
	jr nz,otra_vuelta_de_espera		;94af
	dec d			;94b1   ; tantas centenas como diga D
	jr nz,otra_centena		;94b2
	pop bc			;94b4
	pop af			;94b5
	ret			;94b6

; ----------------------------------------------------------------------
; ===== SE MONTA LA GUERRA =====
; ----------------------------------------------------------------------
monta_las_fichas:		; llena las 230 fichas desde las tablas
	ld a,032h		;94b7   ; cincuenta
	ld (0dea8h),a		;94b9   ; cuantos quedan de los nuestros
	ld a,0b4h		;94bc   ; ciento ochenta
	ld (0dea9h),a		;94be   ; cuantos quedan de los enemigos
	xor a			;94c1
	ld (0deaah),a		;94c2   ; a quien se manda: 0, a todos; 1, al rey; 2, a los soldados; 3, a los caballeros
	ld c,0e6h		;94c5   ; 230
	ld b,000h		;94c7
	ld de,09a9bh		;94c9   ; donde empiezan columnas
otra_columna_de_ficha:
	call ficha_de		;94cc   ; HL = la ficha del personaje B
	ld a,(de)			;94cf
	ld (hl),a			;94d0
	inc de			;94d1
	inc hl			;94d2
	ld a,(de)			;94d3
	ld (hl),a			;94d4
	inc de			;94d5
	inc hl			;94d6
	inc b			;94d7
	dec c			;94d8
	jr nz,otra_columna_de_ficha		;94d9
	ld c,0e6h		;94db
	ld b,000h		;94dd
	ld de,09c67h		;94df   ; donde empiezan filas
otra_fila_de_ficha:
	call ficha_de		;94e2   ; HL = la ficha del personaje B
	inc hl			;94e5
	inc hl			;94e6
	ld a,(de)			;94e7
	ld (hl),a			;94e8
	inc de			;94e9
	inc hl			;94ea
	inc b			;94eb
	dec c			;94ec
	jr nz,otra_fila_de_ficha		;94ed
	ld c,0e6h		;94ef
	ld b,000h		;94f1
	ld de,09d4dh		;94f3   ; clases
otra_clase_de_ficha:
	call ficha_de		;94f6   ; HL = la ficha del personaje B
	inc hl			;94f9
	inc hl			;94fa
	inc hl			;94fb
	ld a,(de)			;94fc
	ld (hl),a			;94fd
	inc de			;94fe
	inc hl			;94ff
	inc b			;9500
	dec c			;9501
	jr nz,otra_clase_de_ficha		;9502
	ld c,032h		;9504   ; los nuestros
	ld b,000h		;9506
otra_fuerza_nuestra:
	call ficha_de		;9508   ; HL = la ficha del personaje B
	inc hl			;950b
	inc hl			;950c
	inc hl			;950d
	ld d,000h		;950e
	ld e,(hl)			;9510
	push hl			;9511
	ld hl,09e33h		;9512   ; fuerzas nuestras
	add hl,de			;9515
	ld a,(hl)			;9516
	pop hl			;9517
	inc hl			;9518
	ld (hl),a			;9519
	inc hl			;951a
	ld (hl),001h		;951b   ; anda
	inc hl			;951d
	ld (hl),000h		;951e   ; ninguna victoria
	inc b			;9520
	dec c			;9521
	jr nz,otra_fuerza_nuestra		;9522
	ld c,0b4h		;9524   ; los enemigos
	ld b,032h		;9526
otra_fuerza_enemiga:
	call ficha_de		;9528   ; HL = la ficha del personaje B
	inc hl			;952b
	inc hl			;952c
	inc hl			;952d
	ld d,000h		;952e
	ld e,(hl)			;9530
	ld a,e			;9531
	cp 006h		;9532   ; el encerrado va rodeado
	call z,rodea_al_encerrado		;9534   ; pone cuatro ladrillos alrededor del encerrado y despeja las esquinas
	push hl			;9537
	ld hl,09e38h		;9538   ; fuerzas enemigas
	add hl,de			;953b
	ld d,(hl)			;953c
	pop hl			;953d
	ld a,(0deabh)		;953e   ; la vuelta, de 0 a 4
	add a,d			;9541   ; un punto mas en cada vuelta
	inc hl			;9542
	ld (hl),a			;9543
	inc hl			;9544
	ld (hl),001h		;9545
	ld a,e			;9547
	cp 007h		;9548
	call z,escondido		;954a   ; esconde al personaje: sale con el encerrado
	inc hl			;954d
	ld (hl),000h		;954e
	inc b			;9550
	dec c			;9551
	jr nz,otra_fuerza_enemiga		;9552
	ret			;9554
escondido:		; esconde al personaje: sale con el encerrado
	ld (hl),000h		;9555
	ret			;9557
rodea_al_encerrado:		; pone cuatro ladrillos alrededor del encerrado y despeja las esquinas
	push af			;9558
	push bc			;9559
	push de			;955a
	push hl			;955b
	call ficha_de		;955c   ; HL = la ficha del personaje B
	ld e,(hl)			;955f
	inc hl			;9560
	ld d,(hl)			;9561
	inc hl			;9562
	ld b,(hl)			;9563
	ex de,hl			;9564
	ld c,000h		;9565
	ld a,0a4h		;9567   ; ladrillo
	push bc			;9569
	push hl			;956a
	dec b			;956b
	call casilla_del_mapa		;956c   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	inc b			;956f
	inc b			;9570
	call casilla_del_mapa		;9571   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	dec b			;9574
	dec hl			;9575
	call casilla_del_mapa		;9576   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	inc hl			;9579
	inc hl			;957a
	call casilla_del_mapa		;957b   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop hl			;957e
	pop bc			;957f
	ld a,b			;9580
	cp 003h		;9581   ; cerca de los bordes no hay sitio
	jr c,rodeado		;9583
	cp 007h		;9585
	jr nc,rodeado		;9587
	dec b			;9589
	dec b			;958a
	dec hl			;958b
	ld a,020h		;958c   ; vacia
	call casilla_del_mapa		;958e   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	inc hl			;9591
	call casilla_del_mapa		;9592   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	inc hl			;9595
	call casilla_del_mapa		;9596   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	inc b			;9599
	inc b			;959a
	inc b			;959b
	inc b			;959c
	call casilla_del_mapa		;959d   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	dec hl			;95a0
	call casilla_del_mapa		;95a1   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	dec hl			;95a4
	call casilla_del_mapa		;95a5   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
rodeado:
	pop hl			;95a8
	pop de			;95a9
	pop bc			;95aa
	pop af			;95ab
	ret			;95ac
vacia_el_mapa:		; pone las 6000 casillas a 20h, vacias
	ld hl,0c002h		;95ad   ; el mapa: 10 filas de 600 casillas
	ld bc,01770h		;95b0
otra_vacia:
	ld (hl),020h		;95b3   ; el mapa: 10 filas de 600 casillas
	inc hl			;95b5
	dec bc			;95b6
	ld a,b			;95b7
	or c			;95b8
	jr nz,otra_vacia		;95b9
	ret			;95bb
siembra_calaveras:		; 50 calaveras por vuelta, desde la segunda, en cualquier sitio
	ld a,(0deabh)		;95bc   ; la vuelta, de 0 a 4
	and a			;95bf   ; en la primera no hay
	ret z			;95c0
	ld d,000h		;95c1
	ld e,a			;95c3
	ld b,032h		;95c4
	call multiplica		;95c6   ; HL = DE por B
	ld b,h			;95c9
	ld c,l			;95ca
otra_calavera:
	push bc			;95cb
	ld de,0000ah		;95cc   ; la fila
	call azar		;95cf   ; DE = un numero al azar, menor que DE
	ld b,e			;95d2
	ld de,0024eh		;95d3   ; la columna, de 0 a 589
	call azar		;95d6   ; DE = un numero al azar, menor que DE
	ex de,hl			;95d9
	ld c,000h		;95da
	ld a,000h		;95dc   ; una calavera
	call casilla_del_mapa		;95de   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop bc			;95e1
	dec bc			;95e2
	ld a,b			;95e3
	or c			;95e4
	jr nz,otra_calavera		;95e5
	ret			;95e7
siembra_flores:		; 40 matas violeta entre las columnas 300 y 399
	ld b,028h		;95e8
otra_flor:
	push bc			;95ea
	ld de,0000ah		;95eb   ; un azar de 0 a 9
	call azar		;95ee   ; DE = un numero al azar, menor que DE
	ld b,e			;95f1
	ld de,00064h		;95f2   ; un azar de 0 a 99
	call azar		;95f5   ; DE = un numero al azar, menor que DE
	ld hl,0012ch		;95f8   ; en los dibujos de los caracteres, tercio 1
	add hl,de			;95fb
	ld c,000h		;95fc
	ld a,090h		;95fe   ; una mata violeta
	call casilla_del_mapa		;9600   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop bc			;9603
	dec b			;9604
	jr nz,otra_flor		;9605
	ret			;9607
siembra_rocas:		; 40 rocas entre las columnas 300 y 399
	ld b,028h		;9608
otra_roca:
	push bc			;960a
	ld de,0000ah		;960b   ; un azar de 0 a 9
	call azar		;960e   ; DE = un numero al azar, menor que DE
	ld b,e			;9611
	ld de,00064h		;9612   ; un azar de 0 a 99
	call azar		;9615   ; DE = un numero al azar, menor que DE
	ld hl,0012ch		;9618   ; en los dibujos de los caracteres, tercio 1
	add hl,de			;961b
	ld c,000h		;961c
	ld a,094h		;961e   ; una roca
	call casilla_del_mapa		;9620   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop bc			;9623
	dec b			;9624
	jr nz,otra_roca		;9625
	ret			;9627
siembra_ladrillos:		; 80 ladrillos entre las columnas 200 y 299
	ld b,050h		;9628
otro_ladrillo:
	push bc			;962a
	ld de,0000ah		;962b   ; un azar de 0 a 9
	call azar		;962e   ; DE = un numero al azar, menor que DE
	ld b,e			;9631
	ld de,00064h		;9632   ; un azar de 0 a 99
	call azar		;9635   ; DE = un numero al azar, menor que DE
	ld hl,000c8h		;9638   ; en los dibujos de los caracteres, tercio 1
	add hl,de			;963b
	ld c,000h		;963c
	ld a,0a4h		;963e   ; ladrillo
	call casilla_del_mapa		;9640   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop bc			;9643
	dec b			;9644
	jr nz,otro_ladrillo		;9645
	ret			;9647
siembra_cactus_1:		; 40 cactus entre las columnas 100 y 199
	ld b,028h		;9648
otro_cactus_1:
	push bc			;964a
	ld de,0000ah		;964b   ; un azar de 0 a 9
	call azar		;964e   ; DE = un numero al azar, menor que DE
	ld b,e			;9651
	ld de,00064h		;9652   ; un azar de 0 a 99
	call azar		;9655   ; DE = un numero al azar, menor que DE
	ld hl,00064h		;9658   ; en los dibujos de los caracteres, tercio 1
	add hl,de			;965b
	ld c,000h		;965c
	ld a,080h		;965e   ; un cactus
	call casilla_del_mapa		;9660   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop bc			;9663
	dec b			;9664
	jr nz,otro_cactus_1		;9665
	ret			;9667
siembra_cactus_2:		; otros 40 cactus en el mismo tramo
	ld b,028h		;9668
otro_cactus_2:
	push bc			;966a
	ld de,0000ah		;966b   ; un azar de 0 a 9
	call azar		;966e   ; DE = un numero al azar, menor que DE
	ld b,e			;9671
	ld de,00064h		;9672   ; un azar de 0 a 99
	call azar		;9675   ; DE = un numero al azar, menor que DE
	ld hl,00064h		;9678   ; en los dibujos de los caracteres, tercio 1
	add hl,de			;967b
	ld c,000h		;967c
	ld a,084h		;967e   ; un cactus claro
	call casilla_del_mapa		;9680   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop bc			;9683
	dec b			;9684
	jr nz,otro_cactus_2		;9685
	ret			;9687
siembra_lomas:		; 20 lomas entre las columnas 76 y 99, delante del castillo
	ld b,014h		;9688
otra_loma:
	push bc			;968a
	ld de,0000ah		;968b   ; un azar de 0 a 9
	call azar		;968e   ; DE = un numero al azar, menor que DE
	ld b,e			;9691
	ld de,00018h		;9692   ; un azar de 0 a 23
	call azar		;9695   ; DE = un numero al azar, menor que DE
	ld hl,0004ch		;9698   ; en los dibujos de los caracteres, tercio 1
	add hl,de			;969b
	ld c,000h		;969c
	ld a,09ch		;969e   ; una loma
	call casilla_del_mapa		;96a0   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop bc			;96a3
	dec b			;96a4
	jr nz,otra_loma		;96a5
	ret			;96a7
siembra_matas_1:		; 20 matas verdes entre las columnas 500 y 589
	ld b,014h		;96a8
otra_mata_1:
	push bc			;96aa
	ld de,0000ah		;96ab   ; un azar de 0 a 9
	call azar		;96ae   ; DE = un numero al azar, menor que DE
	ld b,e			;96b1
	ld de,0005ah		;96b2   ; un azar de 0 a 89
	call azar		;96b5   ; DE = un numero al azar, menor que DE
	ld hl,001f4h		;96b8   ; en los dibujos de los caracteres, tercio 1
	add hl,de			;96bb
	ld c,000h		;96bc
	ld a,088h		;96be   ; una mata
	call casilla_del_mapa		;96c0   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop bc			;96c3
	dec b			;96c4
	jr nz,otra_mata_1		;96c5
	ret			;96c7
siembra_matas_2:		; 10 matas claras en el mismo tramo
	ld b,00ah		;96c8
otra_mata_2:
	push bc			;96ca
	ld de,0000ah		;96cb   ; un azar de 0 a 9
	call azar		;96ce   ; DE = un numero al azar, menor que DE
	ld b,e			;96d1
	ld de,0005ah		;96d2   ; un azar de 0 a 89
	call azar		;96d5   ; DE = un numero al azar, menor que DE
	ld hl,001f4h		;96d8   ; en los dibujos de los caracteres, tercio 1
	add hl,de			;96db
	ld a,08ch		;96dc   ; una mata clara
	call casilla_del_mapa		;96de   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop bc			;96e1
	dec b			;96e2
	jr nz,otra_mata_2		;96e3
	ret			;96e5
planta_arboles:		; 20 arboles de 2x2 entre las columnas 410 y 483
	ld b,014h		;96e6
otro_arbol:
	push bc			;96e8
	ld de,00005h		;96e9   ; en filas pares
	call azar		;96ec   ; DE = un numero al azar, menor que DE
	ld a,e			;96ef
	add a,a			;96f0
	ld b,a			;96f1
	ld de,00019h		;96f2   ; un azar de 0 a 24
	call azar		;96f5   ; DE = un numero al azar, menor que DE
	ld h,d			;96f8
	ld l,e			;96f9
	add hl,de			;96fa   ; y de tres en tres columnas
	add hl,de			;96fb
	ld de,0019ah		;96fc
	add hl,de			;96ff
	ld c,000h		;9700
	ld a,0ach		;9702   ; sus cuatro casillas
	call casilla_del_mapa		;9704   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	inc hl			;9707
	ld a,0b0h		;9708   ; arriba a la derecha
	call casilla_del_mapa		;970a   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	inc b			;970d
	ld a,0b8h		;970e   ; abajo a la derecha
	call casilla_del_mapa		;9710   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	dec hl			;9713
	ld a,0b4h		;9714   ; abajo a la izquierda
	call casilla_del_mapa		;9716   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop bc			;9719
	dec b			;971a
	jr nz,otro_arbol		;971b
	ret			;971d
levanta_cerros:		; pone los cerros, unos abajo y otros arriba, por todo el mapa
	ld b,00ah		;971e
	ld hl,00075h		;9720   ; desde la columna 117
otro_cerro_de_abajo:
	push bc			;9723
	ld de,09781h		;9724   ; rombo de abajo
	push hl			;9727
	ld b,005h		;9728
otra_fila_del_cerro:
	push hl			;972a
	ld c,008h		;972b
otra_casilla_del_cerro:
	ld a,(de)			;972d   ; la casilla del dibujo
	push bc			;972e
	ld c,000h		;972f
	call casilla_del_mapa		;9731   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	inc de			;9734
	inc hl			;9735   ; la columna siguiente
	pop bc			;9736
	dec c			;9737
	jr nz,otra_casilla_del_cerro		;9738
	pop hl			;973a
	inc b			;973b   ; la fila siguiente
	ld a,00ah		;973c
	cp b			;973e
	jr nz,otra_fila_del_cerro		;973f
	pop hl			;9741
	pop bc			;9742
	dec b			;9743
	jr z,cerros_de_arriba		;9744
	ld a,b			;9746
	and 001h		;9747
	ld de,00028h		;9749   ; cada 40...
	jr z,siguiente_cerro		;974c
	ld de,0003ch		;974e   ; ...o 60 columnas, alternas
siguiente_cerro:
	add hl,de			;9751
	jr otro_cerro_de_abajo		;9752
cerros_de_arriba:
	ld b,00ah		;9754
	ld hl,0007ah		;9756   ; desde la 122
otro_cerro_de_arriba:
	push bc			;9759
	ld de,097a9h		;975a   ; rombo de arriba
	push hl			;975d
	ld b,000h		;975e
fila_del_cerro_de_arriba:
	push hl			;9760
	ld c,008h		;9761
casilla_del_cerro_de_arriba:
	ld a,(de)			;9763   ; la casilla del dibujo
	push bc			;9764
	ld c,000h		;9765
	call casilla_del_mapa		;9767   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	inc de			;976a
	inc hl			;976b   ; la columna siguiente
	pop bc			;976c
	dec c			;976d
	jr nz,casilla_del_cerro_de_arriba		;976e
	pop hl			;9770
	inc b			;9771   ; la fila siguiente
	ld a,005h		;9772
	cp b			;9774
	jr nz,fila_del_cerro_de_arriba		;9775
	pop hl			;9777
	ld de,00032h		;9778   ; cada 50
	add hl,de			;977b
	pop bc			;977c
	dec b			;977d
	jr nz,otro_cerro_de_arriba		;977e
	ret			;9780

; ----------------------------------------------------------------------
; DATOS rombo_de_abajo: Cinco filas de ocho casillas: un cerro de la mitad de
;   abajo
;   0x9781..0x97a9  (40 bytes)
DATA_rombo_de_abajo:
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,09ch,09ch,020h,020h,020h	; 9781             ..   
	defb 020h,020h,09ch,098h,098h,09ch,020h,020h,020h,09ch,098h,098h,098h,098h,09ch,020h	; 9791    ....   ...... 
	defb 09ch,098h,098h,098h,098h,098h,098h,09ch	; 97a1  ........

; ----------------------------------------------------------------------
; DATOS rombo_de_arriba: Cinco filas de ocho casillas: un cerro de la mitad de
;   arriba
;   0x97a9..0x97d1  (40 bytes)
DATA_rombo_de_arriba:
	defb 0a0h,098h,098h,098h,098h,098h,098h,0a0h,020h,0a0h,098h,098h,098h,098h,0a0h,020h	; 97a9  ........ ...... 
	defb 020h,020h,0a0h,098h,098h,0a0h,020h,020h,020h,020h,020h,0a0h,0a0h,020h,020h,020h	; 97b9    ....     ..   
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; 97c9          

; ======================================================================
; CODIGO 0x97d1..0x9800  (47 bytes)
; ======================================================================


levanta_el_castillo:		; llena de ladrillo las columnas de 0 a 69 y vacia los pasillos
	ld d,046h		;97d1   ; 70 columnas
	ld hl,00045h		;97d3   ; en los dibujos de los caracteres, tercio 1
columna_del_castillo:
	ld e,00ah		;97d6
	ld b,009h		;97d8
ladrillo_del_castillo:
	ld c,000h		;97da
	ld a,0a4h		;97dc   ; ladrillo
	call casilla_del_mapa		;97de   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	dec b			;97e1
	dec e			;97e2
	jr nz,ladrillo_del_castillo		;97e3
	dec hl			;97e5
	dec d			;97e6
	jr nz,columna_del_castillo		;97e7
	ld de,09800h		;97e9   ; pasillos del castillo
abre_los_pasillos:
	ld a,(de)			;97ec
	cp 0ffh		;97ed
	ret z			;97ef
	ld h,000h		;97f0
	ld l,a			;97f2
	inc de			;97f3
	ld a,(de)			;97f4
	ld b,a			;97f5
	ld c,000h		;97f6
	ld a,020h		;97f8   ; vacia
	call casilla_del_mapa		;97fa   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	inc de			;97fd
	jr abre_los_pasillos		;97fe

; ----------------------------------------------------------------------
; DATOS pasillos_del_castillo: Las casillas que se vacian en el castillo, por
;   columna y fila; acaba en FFh FFh
;   0x9800..0x9a30  (560 bytes)
DATA_pasillos_del_castillo:
	defb 001h,001h,001h,002h,001h,003h,001h,004h,001h,005h,001h,006h,001h,007h,001h,008h	; 9800  ................
	defb 002h,001h,002h,002h,002h,003h,002h,004h,002h,005h,002h,006h,002h,007h,002h,008h	; 9810  ................
	defb 003h,001h,003h,002h,003h,003h,003h,004h,003h,005h,003h,006h,003h,007h,003h,008h	; 9820  ................
	defb 004h,001h,004h,002h,004h,003h,004h,004h,004h,005h,004h,006h,004h,007h,004h,008h	; 9830  ................
	defb 005h,001h,005h,002h,005h,003h,005h,004h,005h,005h,005h,006h,005h,007h,005h,008h	; 9840  ................
	defb 006h,001h,006h,002h,006h,003h,006h,004h,006h,005h,006h,006h,006h,007h,006h,008h	; 9850  ................
	defb 007h,002h,008h,002h,009h,002h,00ah,002h,00ah,003h,00ah,004h,00ah,005h,00ah,006h	; 9860  ................
	defb 00ah,007h,00bh,005h,00bh,006h,00bh,007h,00ch,005h,00ch,006h,00ch,007h,00dh,005h	; 9870  ................
	defb 00dh,006h,00dh,007h,00eh,002h,00eh,003h,00eh,004h,00eh,005h,00fh,002h,010h,002h	; 9880  ................
	defb 011h,002h,012h,002h,012h,003h,012h,004h,012h,005h,012h,006h,012h,007h,013h,002h	; 9890  ................
	defb 013h,007h,014h,002h,014h,003h,014h,004h,014h,005h,014h,006h,014h,007h,015h,002h	; 98a0  ................
	defb 015h,007h,016h,002h,016h,003h,016h,004h,016h,005h,016h,006h,016h,007h,017h,002h	; 98b0  ................
	defb 017h,007h,018h,002h,018h,003h,018h,004h,018h,005h,018h,006h,018h,007h,019h,002h	; 98c0  ................
	defb 019h,007h,01ah,002h,01ah,003h,01ah,004h,01ah,005h,01ah,006h,01ah,007h,01bh,007h	; 98d0  ................
	defb 01ch,007h,01dh,007h,01eh,002h,01eh,003h,01eh,004h,01eh,005h,01eh,006h,01eh,007h	; 98e0  ................
	defb 01fh,001h,01fh,002h,01fh,003h,01fh,004h,01fh,005h,01fh,006h,01fh,007h,01fh,008h	; 98f0  ................
	defb 020h,002h,020h,004h,020h,006h,020h,008h,022h,002h,022h,004h,022h,006h,022h,008h	; 9900   . . . .".".".".
	defb 021h,001h,021h,002h,021h,003h,021h,004h,021h,005h,021h,006h,021h,007h,021h,008h	; 9910  !.!.!.!.!.!.!.!.
	defb 023h,001h,023h,002h,023h,003h,023h,004h,023h,005h,023h,006h,023h,007h,023h,008h	; 9920  #.#.#.#.#.#.#.#.
	defb 024h,002h,024h,004h,024h,006h,024h,008h,026h,002h,026h,004h,026h,006h,026h,008h	; 9930  $.$.$.$.&.&.&.&.
	defb 025h,001h,025h,002h,025h,003h,025h,004h,025h,005h,025h,006h,025h,007h,025h,008h	; 9940  %.%.%.%.%.%.%.%.
	defb 027h,001h,027h,002h,027h,003h,027h,004h,027h,005h,027h,006h,027h,007h,027h,008h	; 9950  '.'.'.'.'.'.'.'.
	defb 028h,002h,028h,004h,028h,006h,028h,008h,029h,001h,029h,002h,029h,003h,029h,004h	; 9960  (.(.(.(.).).).).
	defb 029h,005h,029h,006h,029h,007h,029h,008h,02ah,002h,02ah,003h,02ah,004h,02ah,005h	; 9970  ).).).).*.*.*.*.
	defb 02ah,006h,02ah,007h,02bh,007h,02ch,007h,02dh,007h,02eh,002h,02eh,003h,02eh,004h	; 9980  *.*.+.,.-.......
	defb 02eh,005h,02eh,006h,02eh,007h,02fh,002h,02fh,003h,02fh,004h,030h,002h,030h,003h	; 9990  ....../././.0.0.
	defb 030h,004h,031h,002h,031h,003h,031h,004h,032h,002h,032h,003h,032h,004h,032h,005h	; 99a0  0.1.1.1.2.2.2.2.
	defb 032h,006h,032h,007h,033h,007h,034h,007h,035h,002h,035h,003h,035h,004h,035h,005h	; 99b0  2.2.3.4.5.5.5.5.
	defb 035h,006h,035h,007h,036h,002h,036h,003h,036h,004h,036h,005h,036h,006h,036h,007h	; 99c0  5.5.6.6.6.6.6.6.
	defb 037h,002h,037h,003h,037h,004h,037h,005h,037h,006h,037h,007h,038h,002h,039h,002h	; 99d0  7.7.7.7.7.7.8.9.
	defb 03ah,002h,03ah,003h,03ah,004h,03ah,005h,03ah,006h,03ah,007h,03bh,005h,03bh,006h	; 99e0  :.:.:.:.:.:.;.;.
	defb 03bh,007h,03ch,005h,03ch,006h,03ch,007h,03dh,005h,03dh,006h,03dh,007h,03eh,002h	; 99f0  ;.<.<.<.=.=.=.>.
	defb 03eh,003h,03eh,004h,03eh,005h,03eh,006h,03eh,007h,03fh,002h,040h,002h,041h,002h	; 9a00  >.>.>.>.>.?.@.A.
	defb 041h,003h,041h,004h,042h,002h,042h,003h,042h,004h,042h,005h,042h,006h,042h,007h	; 9a10  A.A.B.B.B.B.B.B.
	defb 043h,002h,043h,007h,044h,007h,045h,007h,046h,006h,046h,007h,046h,008h,0ffh,0ffh	; 9a20  C.C.D.E.F.F.F...

; ======================================================================
; CODIGO 0x9a30..0x9a5d  (45 bytes)
; ======================================================================


levanta_las_carceles:		; cinco carceles, cada cien columnas, con cinco soldados dentro
	ld b,005h		;9a30
	ld hl,00066h		;9a32   ; la 102
otra_carcel:
	push bc			;9a35
	ld de,09a5dh		;9a36   ; carcel
	push hl			;9a39
	ld b,006h		;9a3a
fila_de_la_carcel:
	push hl			;9a3c
	ld c,007h		;9a3d
casilla_de_la_carcel:
	ld a,(de)			;9a3f   ; la casilla del dibujo
	push bc			;9a40
	ld c,000h		;9a41
	call casilla_del_mapa		;9a43   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	inc de			;9a46
	inc hl			;9a47   ; la columna siguiente
	pop bc			;9a48
	dec c			;9a49
	jr nz,casilla_de_la_carcel		;9a4a
	pop hl			;9a4c
	inc b			;9a4d   ; la fila siguiente
	ld a,00ah		;9a4e
	cp b			;9a50
	jr nz,fila_de_la_carcel		;9a51
	pop hl			;9a53
	ld de,00064h		;9a54
	add hl,de			;9a57
	pop bc			;9a58
	dec b			;9a59
	jr nz,otra_carcel		;9a5a
	ret			;9a5c

; ----------------------------------------------------------------------
; DATOS carcel: Cuatro filas de siete casillas: ladrillo, y rejas en los lados
;   0x9a5d..0x9a79  (28 bytes)
DATA_carcel:
	defb 0a4h,0a4h,0a4h,0a4h,0a4h,0a8h,0a8h,0a4h,020h,020h,020h,0a8h,020h,0a8h,0a4h,020h	; 9a5d  ........   . .. 
	defb 020h,020h,0a8h,020h,0a8h,0a4h,0a4h,0a4h,0a4h,0a4h,0a8h,0a8h	; 9a6d    . ........

; ======================================================================
; CODIGO 0x9a79..0x9a9b  (34 bytes)
; ======================================================================


cierra_los_tramos:		; cinco barreras de arriba abajo, en las columnas 99, 199, 299, 399 y 499
	ld hl,0ffffh		;9a79   ; menos uno
	ld b,000h		;9a7c
fila_de_las_barreras:
	push hl			;9a7e
	push bc			;9a7f
	ld c,005h		;9a80
otra_barrera:
	push bc			;9a82
	ld de,00064h		;9a83
	add hl,de			;9a86
	ld c,000h		;9a87
	ld a,0bch		;9a89   ; una barrera
	call casilla_del_mapa		;9a8b   ; la casilla HL, B: con C=0 escribe A en ella, y si no la lee
	pop bc			;9a8e
	dec c			;9a8f
	jr nz,otra_barrera		;9a90
	pop bc			;9a92
	pop hl			;9a93
	inc b			;9a94
	ld a,b			;9a95
	cp 00ah		;9a96
	jr nz,fila_de_las_barreras		;9a98
	ret			;9a9a

; ----------------------------------------------------------------------
; DATOS donde_empiezan_columnas: La columna en que empieza cada uno de los 230
;   0x9a9b..0x9c67  (460 bytes)
DATA_donde_empiezan_columnas:
	defb 055h,002h,052h,002h,052h,002h,052h,002h,053h,002h,053h,002h,053h,002h,054h,002h	; 9a9b  U.R.R.R.S.S.S.T.
	defb 054h,002h,054h,002h,054h,002h,054h,002h,056h,002h,056h,002h,056h,002h,0f7h,001h	; 9aab  T.T.T.T.V.V.V...
	defb 0f8h,001h,0f7h,001h,0f8h,001h,0f9h,001h,093h,001h,094h,001h,093h,001h,094h,001h	; 9abb  ................
	defb 095h,001h,02fh,001h,030h,001h,02fh,001h,030h,001h,031h,001h,0cbh,000h,0cch,000h	; 9acb  ../.0./.0.1.....
	defb 0cbh,000h,0cch,000h,0cdh,000h,067h,000h,068h,000h,067h,000h,068h,000h,069h,000h	; 9adb  ......g.h.g.h.i.
	defb 052h,002h,053h,002h,054h,002h,055h,002h,056h,002h,052h,002h,053h,002h,054h,002h	; 9aeb  R.S.T.U.V.R.S.T.
	defb 055h,002h,056h,002h,048h,002h,047h,002h,046h,002h,045h,002h,044h,002h,030h,002h	; 9afb  U.V.H.G.F.E.D.0.
	defb 032h,002h,031h,002h,02fh,002h,02eh,002h,028h,002h,028h,002h,028h,002h,028h,002h	; 9b0b  2.1./...(.(.(.(.
	defb 028h,002h,01fh,002h,01fh,002h,01fh,002h,01fh,002h,01fh,002h,017h,002h,016h,002h	; 9b1b  (...............
	defb 014h,002h,013h,002h,012h,002h,0ffh,001h,0ffh,001h,0ffh,001h,0fbh,001h,0fbh,001h	; 9b2b  ................
	defb 0d8h,001h,0d8h,001h,0d8h,001h,0d8h,001h,0d8h,001h,0d2h,001h,0d2h,001h,0d2h,001h	; 9b3b  ................
	defb 0d2h,001h,0d2h,001h,0afh,001h,0afh,001h,0afh,001h,0afh,001h,0afh,001h,0afh,001h	; 9b4b  ................
	defb 0afh,001h,0afh,001h,0afh,001h,0afh,001h,0c4h,001h,0c4h,001h,0c4h,001h,0c4h,001h	; 9b5b  ................
	defb 0c4h,001h,09bh,001h,09bh,001h,09bh,001h,097h,001h,097h,001h,07dh,001h,07eh,001h	; 9b6b  ............}.~.
	defb 07ch,001h,07dh,001h,07dh,001h,069h,001h,06ah,001h,068h,001h,069h,001h,069h,001h	; 9b7b  |.}.}.i.j.h.i.i.
	defb 05fh,001h,060h,001h,05eh,001h,05fh,001h,05fh,001h,055h,001h,056h,001h,054h,001h	; 9b8b  _.`.^._._.U.V.T.
	defb 055h,001h,055h,001h,041h,001h,042h,001h,040h,001h,041h,001h,041h,001h,037h,001h	; 9b9b  U.U.A.B.@.A.A.7.
	defb 037h,001h,037h,001h,033h,001h,033h,001h,0ebh,000h,0ech,000h,0edh,000h,0eeh,000h	; 9bab  7.7.3.3.........
	defb 0efh,000h,0f0h,000h,0f1h,000h,0f2h,000h,0f3h,000h,0f4h,000h,0f5h,000h,0f6h,000h	; 9bbb  ................
	defb 0f7h,000h,0f8h,000h,0f9h,000h,0fah,000h,0fbh,000h,0fch,000h,0fdh,000h,0feh,000h	; 9bcb  ................
	defb 0ffh,000h,000h,001h,001h,001h,002h,001h,003h,001h,0d3h,000h,0d3h,000h,0d3h,000h	; 9bdb  ................
	defb 0cfh,000h,0cfh,000h,09fh,000h,09eh,000h,09dh,000h,09ch,000h,09bh,000h,09ah,000h	; 9beb  ................
	defb 099h,000h,098h,000h,097h,000h,096h,000h,095h,000h,094h,000h,093h,000h,092h,000h	; 9bfb  ................
	defb 091h,000h,090h,000h,08fh,000h,08eh,000h,08dh,000h,08ch,000h,08bh,000h,08ah,000h	; 9c0b  ................
	defb 089h,000h,088h,000h,087h,000h,06fh,000h,06fh,000h,06fh,000h,06bh,000h,06bh,000h	; 9c1b  ......o.o.o.k.k.
	defb 002h,000h,001h,000h,003h,000h,002h,000h,002h,000h,032h,000h,033h,000h,034h,000h	; 9c2b  ..........2.3.4.
	defb 035h,000h,036h,000h,020h,000h,021h,000h,028h,000h,02bh,000h,02fh,000h,003h,000h	; 9c3b  5.6. .!.(.+./...
	defb 004h,000h,005h,000h,006h,000h,007h,000h,002h,000h,00bh,000h,00ch,000h,00dh,000h	; 9c4b  ................
	defb 00eh,000h,00fh,000h,03ah,000h,03ah,000h,042h,000h,001h,000h	; 9c5b  ....:.:.B...

; ----------------------------------------------------------------------
; DATOS donde_empiezan_filas: La fila en que empieza cada uno
;   0x9c67..0x9d4d  (230 bytes)
DATA_donde_empiezan_filas:
	defb 006h,003h,006h,009h,005h,006h,007h,004h,005h,006h,007h,008h,005h,006h,007h,007h	; 9c67  ................
	defb 007h,008h,008h,008h,007h,007h,008h,008h,008h,007h,007h,008h,008h,008h,007h,007h	; 9c77  ................
	defb 008h,008h,008h,007h,007h,008h,008h,008h,000h,000h,000h,000h,000h,001h,001h,001h	; 9c87  ................
	defb 001h,001h,005h,005h,005h,005h,005h,002h,002h,002h,002h,002h,007h,005h,006h,008h	; 9c97  ................
	defb 009h,003h,001h,002h,004h,005h,005h,005h,005h,005h,005h,002h,004h,006h,007h,008h	; 9ca7  ................
	defb 005h,006h,007h,008h,009h,000h,001h,002h,003h,004h,000h,001h,002h,003h,004h,005h	; 9cb7  ................
	defb 006h,007h,008h,009h,005h,006h,007h,008h,009h,002h,004h,006h,007h,008h,004h,004h	; 9cc7  ................
	defb 004h,003h,005h,004h,004h,004h,003h,005h,004h,004h,004h,003h,005h,004h,004h,004h	; 9cd7  ................
	defb 003h,005h,004h,004h,004h,003h,005h,002h,004h,006h,007h,008h,000h,001h,002h,003h	; 9ce7  ................
	defb 004h,005h,006h,007h,008h,009h,000h,001h,002h,003h,004h,005h,006h,007h,008h,009h	; 9cf7  ................
	defb 000h,001h,002h,003h,004h,002h,004h,006h,007h,008h,000h,001h,002h,003h,004h,005h	; 9d07  ................
	defb 006h,007h,008h,009h,000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,000h,001h	; 9d17  ................
	defb 002h,003h,004h,002h,004h,006h,007h,008h,007h,007h,007h,006h,008h,003h,003h,003h	; 9d27  ................
	defb 003h,003h,005h,005h,008h,005h,001h,001h,001h,001h,001h,001h,001h,006h,006h,006h	; 9d37  ................
	defb 006h,006h,001h,006h,003h,008h	; 9d47

; ----------------------------------------------------------------------
; DATOS clases: La clase de cada uno: en los 50 nuestros, de 0 a 2; en los 180
;   enemigos, de 0 a 7
;   0x9d4d..0x9e33  (230 bytes)
DATA_clases:
	defb 000h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 9d4d  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 9d5d  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,002h,002h,002h,002h,002h,002h,002h,002h	; 9d6d  ................
	defb 002h,002h,003h,002h,002h,002h,002h,003h,002h,002h,002h,002h,003h,002h,002h,002h	; 9d7d  ................
	defb 002h,003h,002h,002h,002h,002h,003h,002h,002h,002h,002h,004h,004h,004h,004h,004h	; 9d8d  ................
	defb 003h,002h,002h,002h,002h,003h,002h,002h,002h,002h,003h,002h,002h,002h,002h,003h	; 9d9d  ................
	defb 002h,002h,002h,002h,003h,002h,002h,002h,002h,004h,004h,004h,004h,004h,006h,007h	; 9dad  ................
	defb 007h,007h,007h,006h,007h,007h,007h,007h,006h,007h,007h,007h,007h,006h,007h,007h	; 9dbd  ................
	defb 007h,007h,006h,007h,007h,007h,007h,004h,004h,004h,004h,004h,001h,001h,001h,001h	; 9dcd  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 9ddd  ................
	defb 001h,001h,001h,001h,001h,004h,004h,004h,004h,004h,003h,002h,002h,002h,002h,003h	; 9ded  ................
	defb 002h,002h,002h,002h,003h,002h,002h,002h,002h,003h,002h,002h,002h,002h,003h,002h	; 9dfd  ................
	defb 002h,002h,002h,004h,004h,004h,004h,004h,006h,007h,007h,007h,007h,001h,001h,001h	; 9e0d  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,005h,005h,005h,005h	; 9e1d  ................
	defb 005h,005h,005h,005h,005h,000h	; 9e2d

; ----------------------------------------------------------------------
; DATOS fuerzas_nuestras: La fuerza con que empieza cada clase nuestra
;   0x9e33..0x9e38  (5 bytes)
DATA_fuerzas_nuestras:
	defb 016h,003h,00fh,00eh,01bh	; 9e33

; ----------------------------------------------------------------------
; DATOS fuerzas_enemigas: La fuerza de cada clase enemiga, a la que se suma la
;   vuelta
;   0x9e38..0x9e40  (8 bytes)
DATA_fuerzas_enemigas:
	defb 00ah,00ah,001h,005h,003h,019h,003h,007h	; 9e38  ........

; ----------------------------------------------------------------------
; DATOS resto_de_los_colores: Copia de los ultimos 448 bytes de los colores
;   (0xBE40): nadie la lee
;   0x9e40..0xa000  (448 bytes)
DATA_resto_de_los_colores:
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,061h,091h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,061h,091h	; 9e40  ......a.......a.
	defb 061h,091h,061h,091h,061h,091h,061h,051h,061h,091h,061h,091h,061h,091h,051h,051h	; 9e50  a.a.a.aQa.a.a.QQ
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,061h,091h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,061h,091h	; 9e60  ......a.......a.
	defb 061h,091h,061h,091h,061h,091h,051h,051h,061h,091h,061h,091h,061h,091h,061h,051h	; 9e70  a.a.a.QQa.a.a.aQ
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; 9e80  aaaaaaaaaaaaaaaa
	defb 061h,061h,041h,041h,0e1h,051h,051h,051h,061h,016h,041h,041h,0e1h,051h,051h,051h	; 9e90  aaAA.QQQa.AA.QQQ
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; 9ea0  aaaaaaaaaaaaaaaa
	defb 061h,061h,041h,041h,0e1h,051h,051h,051h,061h,046h,041h,041h,0e1h,051h,051h,001h	; 9eb0  aaAA.QQQaFAA.QQ.
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h	; 9ec0  ................
	defb 081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h	; 9ed0  ................
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,081h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,081h	; 9ee0  ................
	defb 081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h	; 9ef0  ................
	defb 0d1h,041h,041h,091h,041h,041h,041h,041h,0d1h,041h,041h,091h,041h,041h,041h,041h	; 9f00  .AA.AAAA.AA.AAAA
	defb 041h,041h,04eh,04eh,0e1h,0e1h,041h,041h,041h,041h,04eh,04eh,0e1h,0e1h,041h,041h	; 9f10  AANN..AAAANN..AA
	defb 0d1h,041h,041h,091h,041h,041h,041h,041h,0d1h,041h,041h,091h,041h,041h,041h,041h	; 9f20  .AA.AAAA.AA.AAAA
	defb 041h,041h,04eh,04eh,0e1h,0e1h,041h,041h,041h,041h,04eh,04eh,0e1h,0e1h,041h,041h	; 9f30  AANN..AAAANN..AA
	defb 0c1h,0c1h,0c1h,0a1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0a1h,0c1h,0c1h,0c1h,0c1h	; 9f40  ................
	defb 0c1h,0ech,0ech,0c1h,0c1h,0e1h,0e1h,0c1h,0c1h,0ceh,0ceh,0c1h,0c1h,0e1h,0e1h,0c1h	; 9f50  ................
	defb 0c1h,0c1h,0c1h,0a1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0a1h,0c1h,0c1h,0c1h,0c1h	; 9f60  ................
	defb 0c1h,0ceh,0ceh,0c1h,0c1h,0e1h,0e1h,0c1h,0c1h,0ceh,0ech,0c1h,0c1h,0e1h,0e1h,0c1h	; 9f70  ................
	defb 0d1h,0d1h,0d1h,001h,061h,061h,061h,0d1h,0d1h,0d1h,0d1h,001h,061h,061h,061h,0d1h	; 9f80  ....aaa.....aaa.
	defb 0d1h,0d1h,051h,051h,051h,051h,0d1h,0d1h,0d1h,0d1h,051h,051h,051h,051h,0d1h,0d1h	; 9f90  ..QQQQ....QQQQ..
	defb 0d1h,0d1h,0d1h,001h,061h,0a1h,061h,0d1h,0d1h,0d1h,0d1h,001h,061h,0a1h,061h,0d1h	; 9fa0  ....a.a.....a.a.
	defb 0d1h,0d1h,051h,051h,051h,051h,0d1h,0d1h,0d1h,0d1h,051h,051h,051h,051h,0d1h,0d1h	; 9fb0  ..QQQQ....QQQQ..
	defb 041h,041h,041h,081h,041h,041h,041h,041h,041h,041h,041h,081h,041h,041h,041h,041h	; 9fc0  AAA.AAAAAAA.AAAA
	defb 041h,041h,041h,0a1h,001h,041h,041h,041h,041h,041h,041h,0a1h,041h,041h,041h,001h	; 9fd0  AAA..AAAAAA.AAA.
	defb 041h,041h,041h,081h,041h,041h,041h,041h,041h,041h,041h,081h,041h,041h,041h,041h	; 9fe0  AAA.AAAAAAA.AAAA
	defb 041h,041h,041h,001h,041h,041h,041h,001h,041h,041h,041h,001h,041h,041h,041h,041h	; 9ff0  AAA.AAA.AAA.AAAA

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_sprites: 48 sprites de 16x16
;   0xa000..0xa600  (1536 bytes)
DATA_dibujos_de_los_sprites:
	defb 007h,007h,00fh,00fh,00bh,01bh,01bh,013h,033h,033h,023h,07fh,063h,043h,0c3h,0c3h	; a000  ........33#.cC..
	defb 03eh,077h,063h,063h,060h,070h,038h,01ch,00eh,007h,003h,003h,063h,063h,077h,03eh	; a010  >wcc`p8.....ccw>
	defb 03eh,077h,063h,063h,060h,060h,060h,060h,060h,060h,060h,060h,063h,063h,077h,03eh	; a020  >wcc````````ccw>
	defb 06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch	; a030  llllllllllllllll
	defb 0ffh,0ffh,0ffh,0fch,0fch,0fch,0f8h,0f8h,0f8h,0f2h,0f3h,0e3h,0e7h,0ffh,0ffh,0ffh	; a040  ................
	defb 0ffh,0ffh,0ffh,0ceh,0cch,08ch,084h,004h,007h,023h,033h,030h,038h,0ffh,0ffh,0ffh	; a050  .........#308...
	defb 0ffh,0ffh,0ffh,001h,000h,0f8h,0fch,01eh,00eh,0c6h,0c4h,008h,019h,0ffh,0ffh,0ffh	; a060  ................
	defb 0ffh,0ffh,0ffh,0e7h,0c7h,08fh,01fh,03fh,03fh,01fh,08fh,0c7h,0e7h,0ffh,0ffh,0ffh	; a070  .......??.......
	defb 03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03fh,03fh,01eh	; a080  ;;;;;;;;;;;;;??.
	defb 0b8h,0b8h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0f9h,0f8h,0f0h	; a090  ................
	defb 07ch,0feh,0ffh,0efh,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0efh,0ffh,0feh,07ch	; a0a0  |..............|
	defb 03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03fh,03fh,01eh	; a0b0  ;;;;;;;;;;;;;??.
	defb 0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b8h,0f9h,0f9h,0f1h	; a0c0  ................
	defb 0ceh,0ceh,0ceh,0ceh,0ceh,0ceh,0ceh,0ceh,0ceh,0ceh,0ceh,0ceh,000h,0ceh,0ceh,0ceh	; a0d0  ................
	defb 0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,07fh,03eh,01ch,01ch,01ch,01ch,01ch,01ch	; a0e0  .........>......
	defb 01eh,03fh,07fh,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,07fh,03fh,01eh	; a0f0  .?.ssssssssss.?.
	defb 039h,039h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0bfh,01fh,00fh	; a100  99..............
	defb 0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,083h,001h	; a110  ................
	defb 080h,081h,083h,083h,083h,083h,083h,083h,083h,083h,083h,083h,083h,0fbh,0f9h,0f8h	; a120  ................
	defb 0f0h,0f9h,0fdh,09dh,09dh,09dh,09dh,09dh,09ch,09ch,09ch,09ch,09ch,0fdh,0f9h,0f1h	; a130  ................
	defb 0feh,0feh,0feh,0c0h,0c0h,0c0h,0fch,0feh,0feh,00eh,00eh,00eh,00eh,0feh,0feh,0fch	; a140  ................
	defb 07fh,0ffh,0ffh,0e0h,0e0h,0e0h,0ffh,0ffh,0ffh,0e0h,0e0h,0e0h,0e0h,0ffh,0ffh,07fh	; a150  ................
	defb 00fh,00fh,00fh,00eh,00eh,00eh,00fh,00fh,00fh,00eh,00eh,00eh,00eh,00fh,00fh,00fh	; a160  ................
	defb 0f3h,0fbh,0fbh,03bh,03bh,03bh,0fbh,0f3h,0f3h,03bh,03bh,03bh,03bh,0fbh,0fbh,0f3h	; a170  ...;;;...;;;;...
	defb 0fch,0feh,0feh,08eh,08eh,08eh,08eh,08eh,0fch,0fch,0feh,09eh,08eh,08eh,08eh,08eh	; a180  ................
	defb 07fh,0ffh,0ffh,0e3h,0e3h,0e3h,0e3h,0e3h,0e3h,0ffh,0ffh,0ffh,0e3h,0e3h,0e3h,0e3h	; a190  ................
	defb 038h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,09dh,09dh,09dh,08fh,08fh,08fh,087h,087h	; a1a0  8...............
	defb 0e3h,0e7h,0efh,0efh,0eeh,0eeh,0eeh,0eeh,0ceh,0ceh,0ceh,08eh,08fh,08fh,007h,003h	; a1b0  ................
	defb 0e1h,0f1h,0f9h,079h,039h,039h,039h,039h,039h,039h,039h,039h,078h,0f9h,0f1h,0e1h	; a1c0  ...y99999999x...
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,000h,0c0h,0c0h,0c0h	; a1d0  ................
	defb 071h,071h,071h,071h,071h,071h,071h,07bh,03fh,01fh,00eh,00eh,00eh,00eh,00eh,00eh	; a1e0  qqqqqqq{?.......
	defb 0c7h,0cfh,0dfh,0deh,0dch,0dch,0dch,0dch,09ch,01ch,01ch,01ch,01eh,01fh,00fh,007h	; a1f0  ................
	defb 0c7h,0e7h,0f7h,0f7h,077h,077h,077h,077h,077h,077h,077h,077h,0f7h,0f7h,0e3h,0c1h	; a200  ....wwwwwwww....
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch,0bch,0fch,0f8h,0f0h	; a210  ................
	defb 03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03fh,03fh,01eh	; a220  ;;;;;;;;;;;;;??.
	defb 0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0f9h,0f9h,0f1h	; a230  ................
	defb 0ceh,0ceh,0cfh,0cfh,0cfh,0cfh,0cfh,0ceh,0ceh,0ceh,0ceh,0ceh,0ceh,0ceh,0ceh,0ceh	; a240  ................
	defb 01ch,01ch,01ch,09ch,09ch,09ch,0dch,0dch,05ch,07ch,07ch,03ch,03ch,03ch,01ch,01ch	; a250  ........\||<<<..
	defb 090h,09eh,086h,08fh,089h,08dh,00fh,087h,0abh,0a8h,02fh,007h,007h,007h,006h,00eh	; a260  ........../.....
	defb 088h,0f8h,0e0h,0f0h,090h,0b0h,0f0h,0e1h,0d5h,015h,0f4h,0e0h,0c0h,0e4h,07ch,038h	; a270  ..............|8
	defb 087h,08fh,08ah,08ah,00fh,0c7h,040h,04fh,06fh,005h,007h,005h,01fh,010h,010h,070h	; a280  ......@Oo......p
	defb 080h,0c0h,0c0h,0c0h,0c0h,080h,000h,0a0h,0b8h,088h,08ch,080h,080h,0f0h,010h,010h	; a290  ................
	defb 080h,082h,086h,08eh,088h,08eh,00eh,0c6h,0eah,06ch,02eh,00fh,000h,007h,006h,00eh	; a2a0  .........l......
	defb 080h,0c0h,0e0h,0f0h,090h,0f0h,0f0h,0e0h,0d4h,0b6h,077h,0f1h,000h,0e4h,07ch,038h	; a2b0  ..........w...|8
	defb 0ffh,080h,0b9h,0a5h,0a5h,0a5h,0b9h,080h,088h,08dh,08ah,088h,088h,080h,0ffh,000h	; a2c0  ................
	defb 0ffh,001h,0c1h,001h,0c1h,001h,0c1h,001h,099h,0a5h,0a5h,0a5h,099h,001h,0ffh,000h	; a2d0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; a2e0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; a2f0  ................
	defb 090h,09eh,086h,08fh,089h,08dh,00fh,087h,0abh,0a8h,02fh,007h,000h,007h,006h,00eh	; a300  ........../.....
	defb 088h,0f8h,0e0h,0f0h,090h,0b0h,0f0h,0e1h,0d5h,015h,0f4h,0e0h,000h,0e2h,07ch,038h	; a310  ..............|8
	defb 010h,01eh,006h,00fh,009h,00bh,00fh,007h,00bh,028h,02fh,047h,0e0h,047h,006h,00eh	; a320  .........(/G.G..
	defb 088h,0f8h,0e0h,0f0h,090h,0d0h,0f0h,0e0h,0d0h,014h,0f4h,0e2h,007h,0e2h,060h,070h	; a330  ..............`p
	defb 010h,01eh,006h,00fh,0c9h,0ebh,00fh,067h,06bh,028h,00fh,007h,000h,007h,006h,00eh	; a340  .......gk(......
	defb 088h,0f8h,0e0h,0f0h,093h,0d7h,0f0h,0e6h,0d6h,014h,0f0h,0e0h,000h,0e0h,060h,070h	; a350  ..............`p
	defb 010h,01eh,006h,00fh,029h,06dh,00fh,064h,06bh,028h,00fh,007h,000h,01fh,018h,038h	; a360  ....)m.dk(.....8
	defb 088h,0f8h,0e0h,0f0h,090h,0b0h,0d0h,020h,0d0h,014h,0f6h,0e0h,006h,0e4h,070h,038h	; a370  ....... ......p8
	defb 025h,017h,01fh,000h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a380  %...............
	defb 0a4h,0e8h,0f8h,000h,000h,063h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a390  .....c..........
	defb 025h,017h,01fh,000h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3a0  %...............
	defb 0a4h,0e8h,0f8h,000h,000h,063h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3b0  .....c..........
	defb 025h,017h,01fh,000h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3c0  %...............
	defb 0a4h,0e8h,0f8h,000h,000h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3d0  .....`..........
	defb 025h,017h,01fh,000h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3e0  %...............
	defb 0a4h,0e8h,0f8h,000h,000h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3f0  .....`..........
	defb 000h,001h,001h,000h,000h,000h,080h,000h,054h,057h,010h,000h,000h,000h,000h,000h	; a400  ........TW......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,02ah,0eah,008h,000h,000h,000h,000h,000h	; a410  ........*.......
	defb 000h,001h,001h,000h,000h,000h,000h,000h,014h,017h,050h,020h,000h,000h,000h,000h	; a420  ..........P ....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,028h,0e8h,00ah,004h,000h,000h,000h,000h	; a430  ........(.......
	defb 000h,001h,001h,000h,000h,000h,060h,000h,014h,017h,010h,000h,000h,000h,000h,000h	; a440  ......`.........
	defb 000h,000h,000h,000h,000h,000h,006h,000h,028h,0e8h,008h,000h,000h,000h,000h,000h	; a450  ........(.......
	defb 000h,001h,001h,000h,000h,000h,060h,000h,014h,017h,010h,000h,000h,000h,000h,000h	; a460  ......`.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,028h,0e8h,008h,006h,000h,000h,000h,000h	; a470  ........(.......
	defb 000h,000h,000h,00fh,00fh,008h,01fh,01fh,018h,03fh,000h,000h,003h,007h,000h,000h	; a480  .........?......
	defb 000h,000h,000h,0f0h,0f0h,010h,0f0h,0f0h,010h,0f0h,000h,007h,007h,000h,000h,000h	; a490  ................
	defb 000h,000h,000h,00fh,00fh,008h,01fh,01fh,01ch,03fh,000h,003h,006h,000h,000h,000h	; a4a0  .........?......
	defb 000h,000h,000h,0f0h,0f0h,010h,0f0h,0f0h,030h,0f0h,000h,007h,007h,000h,000h,000h	; a4b0  ........0.......
	defb 000h,000h,000h,00fh,00fh,008h,01fh,010h,018h,03fh,000h,003h,006h,000h,000h,000h	; a4c0  .........?......
	defb 000h,000h,000h,0f0h,0f0h,010h,0f8h,008h,018h,0fch,000h,060h,030h,000h,000h,000h	; a4d0  ...........`0...
	defb 000h,000h,000h,00fh,00fh,008h,01fh,013h,018h,03fh,000h,003h,003h,001h,000h,000h	; a4e0  .........?......
	defb 000h,000h,000h,0f0h,0f0h,010h,0f8h,0c8h,018h,0fch,000h,060h,060h,040h,000h,000h	; a4f0  ...........``@..
	defb 000h,000h,000h,000h,006h,002h,000h,000h,000h,000h,000h,000h,007h,000h,000h,000h	; a500  ................
	defb 000h,000h,000h,000h,060h,040h,000h,000h,000h,000h,000h,000h,0e0h,000h,000h,000h	; a510  ....`@..........
	defb 000h,000h,000h,000h,006h,004h,000h,000h,000h,000h,000h,000h,007h,000h,000h,000h	; a520  ................
	defb 000h,000h,000h,000h,060h,020h,000h,000h,000h,000h,000h,000h,0e0h,000h,000h,000h	; a530  ....` ..........
	defb 000h,000h,000h,000h,006h,004h,000h,000h,000h,000h,000h,000h,007h,000h,000h,000h	; a540  ................
	defb 000h,000h,000h,000h,060h,020h,000h,000h,000h,000h,000h,000h,0e0h,000h,000h,000h	; a550  ....` ..........
	defb 000h,000h,000h,000h,006h,002h,000h,000h,000h,000h,000h,000h,007h,000h,000h,000h	; a560  ................
	defb 000h,000h,000h,000h,060h,040h,000h,000h,000h,000h,000h,000h,0e0h,000h,000h,000h	; a570  ....`@..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03fh,01fh,01ch,038h,07fh,0eeh	; a580  ..........?..8..
	defb 000h,000h,000h,000h,000h,000h,002h,002h,002h,002h,0f2h,0f8h,0f8h,0e2h,0e2h,072h	; a590  ...............r
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03fh,01ch,019h,03fh,07fh,0cch	; a5a0  ..........?..?..
	defb 000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,0f1h,0f8h,0f8h,0e1h,0f1h,061h	; a5b0  ...............a
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03fh,01ch,019h,03fh,07fh,0ceh	; a5c0  ..........?..?..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0fch,098h,0c8h,0fch,0feh,073h	; a5d0  ...............s
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03fh,01ch,01ch,03eh,07fh,0ceh	; a5e0  ..........?..>..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0fch,098h,098h,0bch,0feh,073h	; a5f0  ...............s

; ----------------------------------------------------------------------
; DATOS dibujos_del_titulo: Los 120 caracteres del rotulo
;   0xa600..0xa9c0  (960 bytes)
DATA_dibujos_del_titulo:
	defb 0ffh,03eh,03dh,01fh,01fh,01fh,00fh,01fh,0feh,00fh,007h,003h,003h,003h,003h,007h	; a600  .>=.............
	defb 01fh,01fh,01fh,01fh,01fh,017h,00fh,01fh,0ffh,00fh,007h,007h,003h,003h,003h,007h	; a610  ................
	defb 000h,080h,0c1h,0e3h,0e7h,0e5h,067h,0c7h,03fh,0f3h,0e0h,0c0h,0c0h,0c0h,0c0h,0c0h	; a620  ......g.?.......
	defb 007h,083h,0c7h,0e7h,0e7h,0e3h,0e1h,0e0h,0c0h,0c0h,0c0h,0c0h,0c0h,0e0h,0f0h,0f8h	; a630  ................
	defb 0e1h,0f0h,0f8h,07ch,03eh,03eh,03eh,03eh,0feh,07eh,07eh,03eh,03eh,00eh,03eh,03eh	; a640  ...|>>>>.~~>>.>>
	defb 03eh,02eh,03ah,03eh,03eh,03eh,07ch,078h,03eh,03fh,03eh,03eh,01eh,03eh,03eh,03eh	; a650  >.:>>>|x>?>>.>>>
	defb 00fh,003h,003h,003h,007h,007h,00fh,01eh,0e0h,0e0h,0e1h,0c3h,0c3h,087h,007h,007h	; a660  ................
	defb 078h,0f0h,0f8h,07ch,03eh,01bh,01fh,00fh,007h,005h,003h,007h,003h,003h,081h,0c0h	; a670  x..|>...........
	defb 03fh,0f3h,0e0h,0c0h,0c0h,0c0h,0c0h,0c0h,0e0h,0f0h,0f8h,07ch,03eh,03eh,03ch,03eh	; a680  ?..........|>><>
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0e0h,0f0h,0f8h,03eh,03eh,01eh,03eh,03eh,03eh,07ch,078h	; a690  ........>>.>>>|x
	defb 001h,007h,01fh,03eh,01eh,03eh,03eh,03fh,0ffh,087h,001h,000h,000h,000h,000h,000h	; a6a0  ...>.>>?........
	defb 01fh,00fh,000h,000h,000h,020h,030h,038h,0ffh,0ffh,00fh,007h,003h,003h,003h,007h	; a6b0  ..... 08........
	defb 03eh,08fh,08fh,087h,085h,007h,007h,007h,0c1h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; a6c0  >...............
	defb 007h,085h,0c3h,067h,0a7h,0e7h,0e3h,0c1h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0e0h	; a6d0  ...g............
	defb 0edh,074h,07ch,07ch,07ch,078h,07ch,07ch,0f6h,07eh,07eh,03ch,03eh,00eh,03eh,03eh	; a6e0  .t|||x||.~~<>.>>
	defb 07ch,074h,078h,07ch,07ch,06ch,05ch,0f8h,03eh,03fh,03eh,03eh,01eh,03eh,03eh,03eh	; a6f0  |tx||l\.>?>>.>>>
	defb 00fh,003h,003h,003h,007h,007h,00fh,01eh,0e0h,0e0h,0e0h,0c0h,0c0h,080h,000h,000h	; a700  ................
	defb 078h,0f0h,0f8h,07ch,03eh,01bh,01fh,00fh,000h,000h,000h,000h,000h,000h,080h,0c0h	; a710  x..|>...........
	defb 03fh,00fh,00fh,01bh,013h,013h,031h,021h,0c0h,0c0h,0c0h,060h,0e0h,0e0h,0f0h,0f0h	; a720  ?.....1!...`....
	defb 020h,060h,07fh,040h,0c0h,080h,080h,080h,0f0h,0f8h,0f8h,0d8h,06ch,07ch,07ch,03eh	; a730   `.@........l||>
	defb 01fh,01fh,018h,010h,000h,000h,000h,000h,00fh,0ffh,000h,001h,007h,000h,000h,000h	; a740  ................
	defb 000h,000h,000h,0c0h,0e0h,0f2h,0f2h,0f2h,000h,000h,000h,000h,000h,049h,049h,049h	; a750  .............III
	defb 0c0h,080h,000h,0c7h,0ffh,0ffh,07fh,07fh,07ch,01fh,000h,080h,080h,000h,000h,000h	; a760  ........|.......
	defb 03fh,03fh,03fh,03fh,03fh,03fh,01eh,00ch,000h,000h,000h,000h,000h,07fh,07fh,07fh	; a770  ??????..........
	defb 0f0h,0e0h,000h,000h,000h,000h,000h,000h,03eh,03eh,030h,020h,000h,000h,000h,000h	; a780  ........>>0 ....
	defb 003h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0c0h,0c0h,0c0h,040h,040h,060h,021h,021h	; a790  ...........@@`!!
	defb 007h,00fh,000h,000h,000h,000h,000h,000h,0e0h,0e0h,000h,000h,000h,000h,000h,000h	; a7a0  ................
	defb 07ch,06ch,05ch,0f8h,0f8h,0f8h,0f8h,0f8h,07fh,01fh,01fh,03eh,03eh,03eh,06ch,074h	; a7b0  |l\........>>>lt
	defb 07ch,01fh,000h,000h,000h,000h,000h,000h,0f0h,0e0h,000h,000h,000h,000h,000h,000h	; a7c0  |...............
	defb 03fh,00fh,00fh,01bh,013h,013h,031h,021h,0c1h,0c0h,0c0h,060h,0e0h,0e0h,0f0h,0f0h	; a7d0  ?.....1!...`....
	defb 03eh,03fh,030h,020h,000h,000h,000h,000h,01fh,0feh,000h,000h,000h,000h,000h,000h	; a7e0  >?0 ............
	defb 0ffh,07eh,07eh,03eh,03eh,03eh,03eh,03eh,0feh,01fh,007h,003h,003h,003h,007h,01fh	; a7f0  .~~>>>>>........
	defb 081h,000h,000h,000h,000h,000h,000h,000h,0f1h,07fh,000h,000h,000h,000h,000h,000h	; a800  ................
	defb 000h,080h,0c1h,0c3h,0c3h,0c1h,083h,003h,01fh,078h,0f0h,0e0h,0e0h,0e0h,0e0h,0f0h	; a810  .........x......
	defb 0f0h,0e0h,000h,000h,000h,000h,000h,000h,03ah,03eh,030h,020h,000h,000h,000h,000h	; a820  ........:>0 ....
	defb 0f0h,078h,018h,008h,008h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh	; a830  .x..............
	defb 007h,00fh,000h,000h,000h,000h,000h,000h,0e1h,0e7h,000h,000h,000h,000h,000h,000h	; a840  ................
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh	; a850  ................
	defb 080h,0c0h,000h,000h,000h,000h,000h,000h,03eh,03fh,030h,020h,000h,000h,000h,000h	; a860  ........>?0 ....
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,080h,0f0h,0fch	; a870  ................
	defb 0f2h,0f2h,0f2h,0f2h,0f2h,0e0h,0c0h,000h,049h,049h,049h,049h,049h,000h,000h,000h	; a880  ........IIIII...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a890  ................
	defb 000h,000h,00ch,01eh,03fh,03fh,03fh,03fh,07fh,07fh,07fh,07fh,07fh,000h,000h,000h	; a8a0  ....????........
	defb 03fh,03fh,03fh,03fh,03fh,07fh,071h,000h,000h,000h,000h,000h,080h,0f0h,0c0h,000h	; a8b0  ?????.q.........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,021h,023h,033h,013h,017h,017h,017h,01fh	; a8c0  ........!#3.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,00fh,00fh,00ch,008h,000h,000h,000h,000h	; a8d0  ................
	defb 0f8h,0e8h,0ech,0e4h,0c5h,0c5h,0c5h,087h,07ch,0f8h,0b8h,0f8h,0f0h,0f0h,0f0h,0e0h	; a8e0  ........|.......
	defb 083h,083h,003h,002h,000h,000h,000h,000h,0e1h,0e7h,000h,000h,000h,000h,000h,000h	; a8f0  ................
	defb 020h,060h,07fh,040h,0c0h,080h,080h,080h,0f0h,0f8h,0f8h,0d8h,06ch,07ch,07ch,03eh	; a900   `.@........l||>
	defb 080h,0c0h,000h,000h,000h,000h,000h,000h,03eh,03fh,030h,020h,000h,000h,000h,000h	; a910  ........>?0 ....
	defb 03eh,01fh,02eh,03eh,03eh,03eh,03eh,03eh,078h,0fch,07ch,036h,03eh,01fh,01fh,00fh	; a920  >..>>>>>x.|6>...
	defb 03eh,03fh,030h,020h,000h,000h,000h,000h,00fh,007h,000h,000h,000h,000h,000h,000h	; a930  >?0 ............
	defb 001h,000h,000h,000h,000h,002h,083h,0c3h,0ffh,0ffh,000h,000h,000h,000h,000h,080h	; a940  ................
	defb 0c3h,0e3h,003h,002h,000h,000h,000h,000h,061h,0ffh,000h,000h,000h,000h,000h,000h	; a950  ........a.......
	defb 0b0h,0f8h,0fch,076h,03ah,03eh,03eh,07ch,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h	; a960  ...v:>>|........
	defb 0f8h,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a970  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h	; a980  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a990  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0ffh,0fch,0f0h,080h,000h,000h,000h	; a9a0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9b0  ................

; ----------------------------------------------------------------------
; DATOS colores_del_titulo: Los colores de los 120 caracteres
;   0xa9c0..0xad80  (960 bytes)
DATA_colores_del_titulo:
	defb 0c0h,0c0h,0c0h,0c1h,021h,021h,021h,031h,0c1h,0c0h,0c0h,0c0h,021h,021h,021h,031h	; a9c0  ....!!!1....!!!1
	defb 031h,0e1h,031h,031h,021h,021h,021h,0c0h,031h,0e1h,031h,031h,021h,021h,021h,0c0h	; a9d0  1.11!!!.1.11!!!.
	defb 000h,0c0h,0c0h,0c0h,021h,021h,021h,031h,0c1h,0c1h,0c0h,0c1h,021h,021h,021h,031h	; a9e0  ....!!!1....!!!1
	defb 031h,0e1h,031h,031h,021h,021h,021h,0c1h,031h,0e1h,031h,031h,021h,021h,021h,0c0h	; a9f0  1.11!!!.1.11!!!.
	defb 0c1h,0c0h,0c0h,0c0h,021h,021h,021h,031h,0c0h,0c0h,0c0h,0c0h,021h,021h,021h,031h	; aa00  ....!!!1....!!!1
	defb 031h,0e1h,031h,031h,021h,021h,021h,0c1h,031h,0e1h,031h,031h,021h,021h,021h,0c0h	; aa10  1.11!!!.1.11!!!.
	defb 0c1h,0c1h,0c1h,0c1h,021h,021h,021h,031h,0c1h,0c1h,0c0h,0c1h,021h,021h,021h,031h	; aa20  ....!!!1....!!!1
	defb 031h,0e1h,031h,031h,021h,021h,021h,0c0h,031h,0e1h,031h,031h,021h,021h,021h,0c0h	; aa30  1.11!!!.1.11!!!.
	defb 0c1h,0c1h,0c0h,0c1h,021h,021h,021h,031h,0c1h,0c0h,0c0h,0c0h,021h,021h,021h,031h	; aa40  ....!!!1....!!!1
	defb 031h,0e1h,031h,031h,021h,021h,021h,0c0h,031h,0e1h,031h,031h,021h,021h,021h,0c1h	; aa50  1.11!!!.1.11!!!.
	defb 0c0h,0c0h,0c0h,0c0h,021h,021h,021h,031h,0c0h,0c0h,0c0h,000h,000h,000h,000h,000h	; aa60  ....!!!1........
	defb 031h,0e1h,021h,000h,000h,021h,021h,0c0h,031h,0e1h,021h,031h,021h,021h,021h,0c0h	; aa70  1.!..!!.1.!1!!!.
	defb 0c0h,0c0h,0c0h,0c0h,021h,021h,021h,031h,0c0h,0c0h,0c0h,0c0h,021h,021h,021h,031h	; aa80  ....!!!1....!!!1
	defb 031h,0e1h,031h,031h,021h,021h,021h,0c0h,031h,0e1h,031h,031h,021h,021h,021h,0c0h	; aa90  1.11!!!.1.11!!!.
	defb 0c0h,0c0h,0c0h,0c0h,021h,021h,021h,031h,0c0h,0c0h,0c0h,0c0h,021h,021h,021h,031h	; aaa0  ....!!!1....!!!1
	defb 031h,0e1h,031h,031h,021h,021h,021h,0c0h,031h,0e1h,031h,031h,021h,021h,021h,0c0h	; aab0  1.11!!!.1.11!!!.
	defb 0c1h,0c1h,0c1h,0c1h,021h,021h,021h,031h,0c1h,0c1h,0c1h,0c1h,021h,021h,0c1h,0c1h	; aac0  ....!!!1....!!..
	defb 031h,0e1h,031h,031h,021h,021h,021h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,021h,0c0h	; aad0  1.11!!!.......!.
	defb 0c0h,0c0h,0c0h,0c0h,021h,021h,021h,031h,0c0h,0c0h,0c0h,0c0h,021h,021h,021h,031h	; aae0  ....!!!1....!!!1
	defb 0c0h,0c0h,031h,031h,021h,021h,021h,0c0h,031h,0e1h,031h,031h,021h,021h,021h,0c0h	; aaf0  ..11!!!.1.11!!!.
	defb 0c0h,0c0h,0c0h,0c0h,000h,000h,000h,000h,0c0h,0c0h,000h,051h,051h,0a1h,0a1h,0a1h	; ab00  ...........QQ...
	defb 071h,071h,071h,0e1h,071h,075h,075h,075h,071h,071h,071h,071h,071h,075h,075h,075h	; ab10  qqq.quuuqqqqquuu
	defb 0c1h,0c1h,0a1h,051h,051h,051h,0b1h,071h,0c0h,0c0h,0d1h,051h,051h,000h,000h,000h	; ab20  ...QQQ.q...QQ...
	defb 0b1h,071h,071h,071h,071h,075h,075h,075h,001h,001h,001h,001h,001h,0f5h,0f5h,0f5h	; ab30  .qqqquuu........
	defb 0c1h,0c0h,000h,000h,000h,000h,000h,000h,0c0h,0c0h,0c0h,0c0h,000h,000h,000h,000h	; ab40  ................
	defb 061h,001h,001h,001h,001h,0f1h,0f1h,0f1h,061h,061h,061h,061h,081h,08fh,08fh,09fh	; ab50  a.......aaaa....
	defb 0c0h,0c0h,000h,000h,000h,000h,000h,000h,0c0h,0c0h,000h,000h,000h,000h,000h,000h	; ab60  ................
	defb 061h,061h,061h,061h,081h,08fh,08fh,09fh,061h,061h,061h,061h,081h,08fh,08fh,09fh	; ab70  aaaa....aaaa....
	defb 0c0h,0c0h,000h,000h,000h,000h,000h,000h,0c1h,0c0h,000h,000h,000h,000h,000h,000h	; ab80  ................
	defb 061h,061h,061h,061h,081h,08fh,08fh,09fh,061h,061h,061h,061h,081h,08fh,08fh,09fh	; ab90  aaaa....aaaa....
	defb 0c1h,0c1h,0c1h,0c1h,000h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,000h,000h,000h,000h,000h	; aba0  ................
	defb 061h,061h,061h,061h,081h,08fh,08fh,09fh,061h,061h,061h,061h,081h,08fh,08fh,09fh	; abb0  aaaa....aaaa....
	defb 0c0h,001h,001h,001h,001h,001h,001h,001h,0c0h,0c0h,000h,000h,000h,000h,000h,000h	; abc0  ................
	defb 001h,021h,061h,061h,081h,08fh,08fh,09fh,061h,061h,061h,061h,081h,08fh,08fh,09fh	; abd0  .!aa....aaaa....
	defb 0c0h,0c0h,001h,001h,001h,001h,001h,001h,0c0h,0c0h,0c0h,0c0h,000h,000h,000h,000h	; abe0  ................
	defb 061h,061h,061h,061h,081h,01fh,01fh,01fh,001h,001h,001h,001h,001h,0f1h,0f1h,0f1h	; abf0  aaaa............
	defb 0c0h,0c0h,000h,000h,000h,000h,000h,000h,0c0h,0c0h,000h,000h,000h,000h,000h,000h	; ac00  ................
	defb 001h,001h,001h,001h,001h,0f1h,0f1h,0f1h,001h,001h,001h,001h,001h,0f1h,0f1h,0f1h	; ac10  ................
	defb 0c0h,0c0h,001h,001h,001h,001h,001h,001h,0c0h,0c0h,0c0h,0c0h,000h,000h,000h,000h	; ac20  ................
	defb 001h,001h,001h,001h,001h,0f1h,0f1h,0f1h,001h,001h,001h,001h,001h,0f1h,0f1h,0f1h	; ac30  ................
	defb 075h,054h,054h,054h,054h,051h,041h,071h,075h,054h,054h,054h,054h,071h,071h,071h	; ac40  uTTTTQAquTTTTqqq
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; ac50  ................
	defb 075h,074h,074h,074h,074h,071h,071h,071h,0f5h,0e4h,0e4h,0e4h,0e4h,0a1h,0a1h,0a1h	; ac60  uttttqqq........
	defb 071h,0b1h,071h,0b1h,051h,051h,051h,001h,001h,001h,001h,001h,051h,051h,051h,061h	; ac70  q.q.QQQ.....QQQa
	defb 0f1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,001h,09fh,09eh,09eh,09eh,09eh,081h,081h,061h	; ac80  ...............a
	defb 001h,001h,001h,001h,001h,001h,001h,001h,061h,061h,061h,061h,001h,001h,001h,001h	; ac90  ........aaaa....
	defb 09fh,09eh,09eh,09eh,08eh,081h,081h,061h,09fh,09eh,09eh,09eh,08eh,081h,081h,061h	; aca0  .......a.......a
	defb 061h,061h,061h,061h,001h,001h,001h,001h,061h,061h,000h,000h,000h,000h,000h,000h	; acb0  aaaa....aa......
	defb 09fh,09eh,09eh,09eh,08eh,081h,081h,061h,09fh,09eh,09eh,09eh,08eh,081h,081h,061h	; acc0  .......a.......a
	defb 061h,061h,001h,001h,001h,001h,001h,001h,061h,061h,061h,061h,000h,000h,000h,000h	; acd0  aa......aaaa....
	defb 09fh,09eh,09eh,09eh,08eh,081h,081h,061h,09fh,09eh,09eh,09eh,08eh,081h,081h,061h	; ace0  .......a.......a
	defb 061h,061h,061h,061h,001h,001h,001h,001h,061h,061h,001h,001h,001h,001h,001h,001h	; acf0  aaaa....aa......
	defb 09fh,09eh,09eh,09eh,09eh,081h,081h,061h,091h,09eh,08eh,08eh,08eh,001h,001h,061h	; ad00  .......a.......a
	defb 061h,061h,061h,061h,001h,001h,001h,001h,061h,061h,001h,001h,001h,001h,001h,001h	; ad10  aaaa....aa......
	defb 09fh,09eh,09eh,09eh,08eh,081h,081h,061h,0f1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,001h	; ad20  .......a........
	defb 061h,061h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; ad30  aa..............
	defb 0f1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,001h,0f1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,001h	; ad40  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; ad50  ................
	defb 0f1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,001h,0f1h,0e1h,0e1h,0e1h,0e1h,001h,001h,001h	; ad60  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; ad70  ................

; ----------------------------------------------------------------------
; DATOS relleno_3: 00h y FFh alternados
;   0xad80..0xaff0  (624 bytes)
DATA_relleno_3:
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ad80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ad90  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ada0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; adb0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; adc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; add0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ade0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; adf0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae10  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae30  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae50  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae70  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae90  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aea0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aeb0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aec0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aed0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aee0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aef0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af00  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af10  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af20  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af30  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af40  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af50  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af60  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af70  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af80  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af90  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; afa0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; afb0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; afc0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; afd0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; afe0  ................

; ----------------------------------------------------------------------
; DATOS firma: "ASCII-MSX" y siete bytes que nadie lee
;   0xaff0..0xb000  (16 bytes)
DATA_firma:
	defb 041h,053h,043h,049h,049h,02dh,04dh,053h,058h,011h,04dh,015h,000h,030h,000h,030h	; aff0  ASCII-MSX.M..0.0

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_caracteres: 256 caracteres: cada casilla del mapa son
;   cuatro seguidos
;   0xb000..0xb800  (2048 bytes)
DATA_dibujos_de_los_caracteres:
	defb 000h,003h,00fh,01fh,03eh,038h,070h,076h,000h,0c0h,0f0h,0f8h,07ch,01ch,00eh,06eh	; b000  ....>8pv....|..n
	defb 076h,070h,030h,03ah,01ah,00fh,003h,000h,06eh,00eh,01ch,0bch,0b8h,0f0h,0c0h,000h	; b010  vp0:....n.......
	defb 0a1h,0a7h,0e5h,045h,047h,042h,039h,007h,080h,0c0h,060h,060h,0cah,08ch,00eh,0c8h	; b020  ...EGB9...``....
	defb 001h,007h,061h,0b7h,095h,087h,0c0h,020h,038h,0c0h,000h,0c0h,040h,0f8h,008h,00eh	; b030  ..a.... 8...@...
	defb 001h,007h,005h,005h,007h,002h,001h,077h,080h,0c0h,060h,065h,0c6h,087h,004h,0c8h	; b040  .......w..`e....
	defb 041h,0e7h,0a1h,007h,03dh,027h,020h,038h,030h,0c0h,000h,0cch,05ah,0f2h,006h,008h	; b050  A...=' 80...Z...
	defb 002h,003h,091h,09eh,0d3h,0eeh,07bh,03fh,000h,080h,001h,083h,04eh,05ah,070h,0c8h	; b060  ......{?....NZp.
	defb 00eh,013h,0abh,068h,037h,004h,007h,000h,078h,0d1h,05ah,0b5h,0eah,0b0h,040h,000h	; b070  ...h7...x.Z...@.
	defb 003h,007h,01fh,039h,070h,0e7h,0c4h,0c4h,0c0h,0e0h,0f8h,09ch,00eh,0c7h,023h,023h	; b080  ...9p.........##
	defb 0c7h,0c4h,0c4h,0c7h,070h,030h,01fh,00fh,0c3h,023h,023h,0c3h,00eh,00ch,0f8h,0f0h	; b090  ....p0...##.....
	defb 003h,007h,01fh,039h,070h,0e7h,0c4h,0c4h,0c0h,0e0h,0f8h,09ch,00eh,0c7h,023h,023h	; b0a0  ...9p.........##
	defb 0c7h,0c4h,0c4h,0c7h,070h,018h,00fh,007h,0c3h,023h,023h,0c3h,00eh,01ch,0f8h,0f0h	; b0b0  ....p....##.....
	defb 000h,018h,03ch,07eh,07eh,03ch,018h,000h,000h,041h,022h,014h,008h,014h,022h,041h	; b0c0  ..<~~<...A"..."A
	defb 000h,041h,022h,014h,008h,014h,022h,041h,000h,018h,03ch,07eh,07eh,03ch,018h,000h	; b0d0  .A"..."A..<~~<..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,03ch,03ch,03ch,03ch,03ch,03ch,000h	; b0e0  .........<<<<<<.
	defb 000h,03ch,03ch,03ch,03ch,03ch,03ch,000h,000h,000h,07eh,000h,000h,07eh,000h,000h	; b0f0  .<<<<<<...~..~..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b100  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b110  ................
	defb 000h,01ch,022h,022h,022h,022h,022h,01ch,000h,008h,018h,028h,008h,008h,008h,03eh	; b120  .."""""....(...>
	defb 000h,01ch,022h,002h,00ch,030h,020h,03eh,000h,01ch,022h,002h,01ch,002h,022h,01ch	; b130  .."..0 >.."...".
	defb 000h,004h,00ch,014h,024h,07eh,004h,004h,000h,03eh,020h,038h,004h,002h,024h,018h	; b140  ....$~...> 8..$.
	defb 000h,00ch,010h,020h,03ch,022h,022h,01ch,000h,03eh,022h,004h,008h,008h,008h,008h	; b150  ... <""..>".....
	defb 000h,01ch,022h,022h,01ch,022h,022h,01ch,000h,01ch,022h,022h,01eh,002h,004h,018h	; b160  .."".""...""....
	defb 000h,000h,000h,034h,02ah,02ah,02ah,02ah,000h,044h,048h,050h,068h,044h,042h,000h	; b170  ...4****.DHPhDB.
	defb 090h,09eh,086h,08fh,089h,08dh,00fh,087h,088h,0f8h,0e0h,0f0h,090h,0b0h,0f0h,0e1h	; b180  ................
	defb 0abh,0a8h,02fh,007h,007h,007h,006h,00eh,02ah,0eah,0f4h,0e0h,0c0h,0e4h,07ch,038h	; b190  ../.....*.....|8
	defb 010h,09eh,086h,08fh,089h,08dh,08fh,007h,088h,0f8h,0e0h,0f0h,090h,0b0h,0f0h,0e0h	; b1a0  ................
	defb 054h,057h,08fh,007h,007h,027h,03eh,01ch,02ah,0eah,0f1h,0e0h,0c0h,0e0h,060h,070h	; b1b0  TW...'>.*.....`p
	defb 011h,01fh,007h,00fh,009h,00dh,00fh,087h,009h,079h,061h,0f1h,091h,0b1h,0f0h,0e1h	; b1c0  .........ya.....
	defb 0abh,0a8h,02fh,007h,003h,027h,03eh,01ch,0d5h,015h,0f4h,0e0h,0e0h,0e0h,060h,070h	; b1d0  ../..'>.......`p
	defb 011h,01fh,007h,00fh,009h,00dh,00fh,007h,008h,079h,061h,0f1h,091h,0b1h,0f1h,0e0h	; b1e0  .........ya.....
	defb 0abh,0a8h,08fh,007h,003h,007h,006h,00eh,0d5h,015h,0f1h,0e0h,0e0h,0e4h,07ch,038h	; b1f0  ..............|8
	defb 087h,08fh,08ah,08ah,00fh,0c7h,040h,04fh,080h,0c0h,0c0h,0c0h,0c0h,080h,000h,0a0h	; b200  ......@O........
	defb 06fh,005h,007h,005h,01fh,010h,010h,070h,0b8h,088h,08ch,080h,080h,0f0h,010h,010h	; b210  o......p........
	defb 007h,00fh,00ah,02ah,04fh,087h,000h,0cfh,080h,0c0h,0c0h,0c0h,0cch,088h,008h,0b8h	; b220  ...*O...........
	defb 06fh,005h,007h,005h,01fh,050h,030h,010h,0a0h,080h,080h,080h,080h,070h,020h,000h	; b230  o....P0......p .
	defb 001h,003h,003h,003h,003h,001h,000h,005h,0e1h,0f1h,051h,051h,0f0h,0e3h,002h,0f2h	; b240  ..........QQ....
	defb 01dh,011h,031h,001h,001h,00fh,008h,008h,0f6h,0a0h,0e0h,0a0h,0f8h,008h,008h,00eh	; b250  ..1.............
	defb 001h,003h,003h,003h,033h,011h,010h,01dh,0e0h,0f0h,050h,054h,0f2h,0e1h,000h,0f3h	; b260  ....3.....PT....
	defb 005h,001h,001h,001h,001h,00eh,004h,000h,0f6h,0a0h,0e0h,0a0h,0f8h,00ah,00ch,008h	; b270  ................
	defb 080h,082h,086h,08eh,088h,08eh,00eh,0c6h,080h,0c0h,0e0h,0f0h,090h,0f0h,0f0h,0e0h	; b280  ................
	defb 0eah,06ch,02eh,00fh,000h,007h,006h,00eh,0d4h,0b6h,077h,0f1h,000h,0e4h,07ch,038h	; b290  .l........w...|8
	defb 000h,082h,086h,08eh,088h,08eh,08eh,006h,080h,0c0h,0e0h,0f0h,090h,0f0h,0f0h,0e0h	; b2a0  ................
	defb 0eah,0ech,02eh,00fh,000h,027h,03eh,01ch,0d7h,0b7h,075h,0f0h,000h,0e0h,060h,070h	; b2b0  .....'>...u...`p
	defb 001h,003h,007h,00fh,009h,00fh,00fh,007h,001h,041h,061h,071h,011h,071h,070h,063h	; b2c0  .........Aaq.qpc
	defb 02bh,0edh,0eeh,08fh,000h,027h,03eh,01ch,057h,036h,074h,0f0h,000h,0e0h,060h,070h	; b2d0  +....'>.W6t...`p
	defb 001h,003h,007h,00fh,009h,00fh,00fh,007h,000h,041h,061h,071h,011h,071h,071h,060h	; b2e0  .........Aaq.qq`
	defb 0ebh,0edh,0aeh,00fh,000h,007h,006h,00eh,057h,037h,074h,0f0h,000h,0e4h,07ch,038h	; b2f0  ........W7t...|8
	defb 08fh,09fh,097h,092h,01fh,0cfh,040h,04fh,0d0h,0d0h,070h,040h,0c0h,080h,000h,0a0h	; b300  ......@O..p@....
	defb 06fh,005h,007h,005h,01fh,018h,018h,078h,0b8h,088h,08ch,080h,080h,0f8h,018h,018h	; b310  o......x........
	defb 00fh,01fh,017h,032h,05fh,08fh,000h,0cfh,0d0h,0d0h,070h,040h,0cch,088h,008h,0b8h	; b320  ...2_.....p@....
	defb 06fh,005h,007h,005h,01fh,078h,038h,018h,0a0h,080h,080h,080h,080h,078h,030h,020h	; b330  o....x8......x0 
	defb 00bh,00bh,00eh,002h,003h,001h,000h,005h,0f1h,0f9h,0e9h,049h,0f8h,0f3h,002h,0f2h	; b340  ...........I....
	defb 01dh,011h,031h,001h,001h,01fh,018h,018h,0f6h,0a0h,0e0h,0a0h,0f8h,018h,018h,01eh	; b350  ..1.............
	defb 00bh,00bh,00eh,002h,033h,011h,010h,01dh,0f0h,0f8h,0e8h,04ch,0fah,0f1h,000h,0f3h	; b360  ....3......L....
	defb 005h,001h,001h,001h,001h,01eh,00ch,004h,0f6h,0a0h,0e0h,0a0h,0f8h,01eh,01ch,018h	; b370  ................
	defb 081h,083h,086h,08eh,088h,08eh,00eh,0c7h,080h,0c0h,0e0h,00fh,030h,0f0h,0f0h,0e0h	; b380  ............0...
	defb 0ebh,06dh,02eh,00fh,000h,007h,006h,00eh,0d4h,0b6h,077h,0f1h,000h,0e4h,07ch,038h	; b390  .m........w...|8
	defb 001h,083h,086h,08eh,088h,08eh,08eh,007h,080h,0c0h,0e0h,0f0h,030h,0f0h,0f1h,0e3h	; b3a0  ............0...
	defb 0ebh,0edh,02eh,00fh,000h,027h,03eh,01ch,0d6h,0b6h,074h,0f0h,000h,0e0h,060h,070h	; b3b0  .....'>...t...`p
	defb 001h,003h,007h,00fh,00ch,00fh,00fh,007h,081h,0c1h,061h,071h,011h,071h,070h,0e3h	; b3c0  ..........aq.qp.
	defb 02bh,06dh,0eeh,08fh,000h,027h,03eh,01ch,0d7h,0b6h,074h,0f0h,000h,0e0h,060h,070h	; b3d0  +m...'>...t...`p
	defb 001h,003h,007h,00fh,00ch,00fh,08fh,0c7h,080h,0c1h,061h,071h,011h,071h,071h,0e0h	; b3e0  ..........aq.qq.
	defb 0ebh,06dh,02eh,00fh,000h,007h,006h,00eh,0d7h,0b7h,074h,0f0h,000h,0e4h,07ch,038h	; b3f0  .m........t...|8
	defb 000h,000h,002h,007h,007h,007h,007h,007h,000h,000h,000h,000h,008h,01ch,01ch,01ch	; b400  ................
	defb 007h,007h,003h,018h,03ch,07eh,07fh,0ffh,01ch,0fch,0f8h,070h,070h,070h,070h,0f8h	; b410  ....<~.....pppp.
	defb 001h,003h,003h,003h,003h,003h,003h,033h,000h,080h,080h,080h,098h,098h,0f8h,0f0h	; b420  .......3........
	defb 033h,033h,03fh,01fh,003h,003h,00fh,000h,080h,080h,080h,080h,080h,080h,0e0h,000h	; b430  33?.............
	defb 002h,032h,01ah,00eh,003h,002h,003h,030h,040h,048h,048h,0ceh,088h,018h,0b0h,0e0h	; b440  .2.....0@HH.....
	defb 00ch,007h,001h,001h,003h,002h,00fh,000h,040h,0c8h,00eh,038h,0e0h,000h,080h,000h	; b450  ........@..8....
	defb 001h,009h,03dh,007h,001h,005h,045h,079h,000h,010h,014h,038h,060h,0c0h,008h,018h	; b460  ..=...Ey...8`...
	defb 019h,00dh,007h,003h,001h,001h,00fh,000h,030h,0e2h,00eh,018h,0f0h,000h,0e0h,000h	; b470  ........0.......
	defb 000h,000h,000h,003h,007h,007h,00fh,001h,000h,000h,0e0h,0d0h,068h,0b4h,0eah,0f6h	; b480  ............h...
	defb 00eh,01fh,01fh,03eh,03fh,01eh,000h,000h,0dah,076h,07eh,07ch,0b8h,000h,000h,000h	; b490  ...>?....v~|....
	defb 000h,000h,000h,001h,003h,003h,007h,007h,000h,000h,000h,0c0h,0c0h,0e0h,0e0h,0f0h	; b4a0  ................
	defb 00fh,00fh,01fh,01eh,01eh,03eh,07dh,000h,0f0h,0f0h,000h,078h,0f8h,0fch,0feh,000h	; b4b0  .....>}....x....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b4c0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b4d0  ................
	defb 001h,007h,00fh,01fh,01fh,03fh,07fh,07fh,080h,0e0h,0f0h,0f8h,0f8h,0fch,0feh,0feh	; b4e0  .....?..........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b4f0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b500  ................
	defb 07fh,07fh,03fh,01fh,01fh,00fh,007h,001h,0feh,0feh,0fch,0f8h,0f8h,0f0h,0e0h,080h	; b510  ..?.............
	defb 077h,077h,077h,000h,0ddh,0ddh,0ddh,000h,077h,077h,077h,000h,0ddh,0ddh,0ddh,000h	; b520  www.....www.....
	defb 077h,077h,077h,000h,0ddh,0ddh,0ddh,000h,077h,077h,077h,000h,0ddh,0ddh,0ddh,000h	; b530  www.....www.....
	defb 010h,010h,010h,010h,0ffh,010h,010h,010h,084h,084h,084h,084h,0ffh,084h,084h,084h	; b540  ................
	defb 0ffh,010h,010h,010h,010h,0ffh,010h,010h,0ffh,084h,084h,084h,084h,0ffh,084h,084h	; b550  ................
	defb 000h,000h,000h,000h,000h,005h,006h,01eh,000h,052h,06fh,055h,07dh,0efh,0afh,07dh	; b560  .........RoU}..}
	defb 017h,005h,03ch,01bh,038h,0f6h,09ch,07dh,0feh,03fh,0d8h,0dfh,0c1h,0cbh,0feh,0f7h	; b570  ..<.8..}.?......
	defb 0c8h,0feh,0d6h,07ah,0deh,09ah,0d9h,0dfh,000h,000h,000h,000h,080h,080h,0c0h,040h	; b580  ...z...........@
	defb 06dh,0edh,0ffh,0dbh,052h,0ech,066h,07eh,030h,0e0h,0e0h,0fch,0d0h,0fch,0c4h,07bh	; b590  m...R.f~0......{
	defb 06fh,0bdh,0ebh,05fh,0e7h,05eh,04bh,07ah,013h,013h,0f3h,0ffh,0a9h,076h,0efh,065h	; b5a0  o.._.^Kz.....v.e
	defb 00fh,00fh,001h,000h,003h,003h,002h,01fh,0bfh,0d6h,0d6h,076h,0f8h,0ffh,0c8h,0edh	; b5b0  ...........v....
	defb 0e7h,0e7h,0feh,067h,07bh,0dfh,0bah,0efh,0d5h,0fbh,0ceh,0f6h,076h,0ach,078h,0d8h	; b5c0  ...g{.......v.x.
	defb 0f7h,0efh,07dh,0afh,0b7h,0ebh,0e5h,0a8h,000h,000h,000h,080h,080h,040h,0c0h,070h	; b5d0  ..}..........@.p
	defb 04fh,027h,013h,008h,013h,027h,04fh,09fh,0d8h,0bch,07eh,0ffh,07eh,0bch,0d8h,0e0h	; b5e0  O'...'O...~.~...
	defb 04fh,027h,013h,008h,013h,027h,04fh,09fh,0d8h,0bch,07eh,0ffh,07eh,0bch,0d8h,0e0h	; b5f0  O'...'O...~.~...
	defb 025h,017h,01fh,00fh,00fh,006h,01fh,01fh,0a4h,0e8h,0f8h,0f0h,0f0h,062h,0f2h,0f2h	; b600  %............b..
	defb 018h,03fh,03fh,01fh,01fh,03fh,07ch,0eeh,012h,0f2h,0f2h,0f0h,0f0h,0e2h,0e2h,072h	; b610  .??..?|........r
	defb 025h,017h,01fh,00fh,00fh,006h,00fh,01fh,0a4h,0e8h,0f8h,0f0h,0f0h,064h,0f4h,0f4h	; b620  %............d..
	defb 01eh,0dfh,0dfh,0ffh,01fh,01fh,03eh,077h,014h,0f4h,0f4h,0f8h,0f8h,0e4h,074h,004h	; b630  ......>w......t.
	defb 03ch,01fh,00bh,00dh,00eh,00fh,007h,007h,03ch,078h,051h,031h,071h,071h,0e1h,0e1h	; b640  <.......<xQ1qq..
	defb 028h,06fh,0efh,0e0h,0c7h,08eh,01ch,03ch,017h,0f7h,0f6h,000h,0f0h,030h,038h,000h	; b650  (o.....<.....08.
	defb 03ch,01fh,00bh,00dh,00eh,00fh,0c7h,0e7h,01dh,079h,051h,031h,071h,071h,0e0h,0e3h	; b660  <........yQ1qq..
	defb 067h,068h,02fh,000h,007h,00eh,01ch,000h,0e7h,016h,0f4h,000h,0e0h,070h,030h,070h	; b670  gh/..........p0p
	defb 001h,003h,007h,006h,007h,007h,007h,00bh,080h,0c0h,0e0h,020h,061h,061h,0e1h,0d1h	; b680  ........... aa..
	defb 03ch,07fh,067h,067h,007h,037h,036h,03ch,039h,006h,0efh,0e6h,0e0h,0f0h,038h,01ch	; b690  <.gg.76<9.....8.
	defb 001h,003h,007h,006h,007h,007h,007h,00bh,080h,0c0h,0e0h,020h,060h,068h,0ech,0c6h	; b6a0  ........... `h..
	defb 01ch,03fh,07fh,077h,007h,007h,07eh,070h,033h,00fh,0feh,0f0h,0e0h,0f2h,03eh,000h	; b6b0  .?.w..~p3.....>.
	defb 003h,01fh,01dh,00eh,007h,007h,007h,000h,040h,079h,079h,051h,021h,061h,061h,000h	; b6c0  ........@yyQ!aa.
	defb 00fh,0afh,0ach,081h,007h,000h,006h,00eh,0f5h,0f5h,030h,080h,0e0h,008h,070h,020h	; b6d0  ..........0...p 
	defb 003h,01fh,01dh,00eh,007h,007h,007h,000h,041h,079h,079h,051h,021h,061h,060h,001h	; b6e0  ........AyyQ!a`.
	defb 00fh,02fh,0ach,081h,087h,010h,00eh,006h,0f5h,0f4h,030h,080h,0e0h,000h,060h,070h	; b6f0  ./........0...`p
	defb 001h,003h,003h,006h,003h,003h,002h,032h,080h,0c0h,0c0h,060h,0c6h,0cah,04ah,04ah	; b700  .......2...`..JJ
	defb 073h,0e1h,0fbh,0fdh,003h,007h,01ch,01ch,0d2h,082h,0efh,0dfh,0c0h,0e0h,038h,038h	; b710  s.............88
	defb 001h,003h,003h,006h,003h,003h,003h,003h,080h,0cch,0d0h,060h,0d8h,0ceh,0c2h,0c2h	; b720  ...........`....
	defb 0c3h,0c1h,0fbh,0fdh,003h,007h,00eh,00eh,0c3h,083h,0efh,0dfh,0c0h,0e0h,070h,070h	; b730  ..............pp
	defb 060h,06eh,07fh,00eh,01fh,0efh,0ech,0c3h,006h,076h,0feh,070h,0f8h,0f7h,037h,0c3h	; b740  `n.......v.p..7.
	defb 0dah,060h,070h,00fh,004h,00fh,01eh,03eh,05bh,0f9h,0f1h,0f0h,020h,0f0h,078h,07ch	; b750  .`p....>[... .x|
	defb 060h,06eh,07fh,00eh,0dfh,0ech,0ech,0c3h,006h,076h,0feh,070h,0fbh,037h,037h,0c3h	; b760  `n.......v.p.77.
	defb 0cah,0cfh,08fh,00fh,004h,00fh,01eh,01eh,053h,0f1h,00eh,0f0h,020h,0f0h,078h,0f0h	; b770  ........S... .x.
	defb 003h,006h,00eh,000h,00fh,009h,00fh,0c0h,0c0h,060h,070h,000h,0f0h,090h,0b0h,003h	; b780  .........`p.....
	defb 0cfh,0c7h,0c0h,0efh,06fh,00fh,01eh,01ch,0b3h,0e3h,003h,0f7h,0f6h,0f0h,078h,038h	; b790  ....o.........x8
	defb 003h,006h,00eh,000h,00fh,006h,00fh,030h,0c0h,060h,070h,000h,0f0h,060h,0b0h,00ch	; b7a0  .......0.`p..`..
	defb 06fh,067h,060h,06fh,06fh,00fh,01eh,01ch,0f6h,0e6h,006h,0f6h,0f6h,0f0h,078h,038h	; b7b0  og`oo.........x8
	defb 001h,003h,006h,001h,0c6h,0c7h,0f6h,076h,080h,0c0h,060h,080h,060h,0efh,06fh,063h	; b7c0  .......v..`.`.oc
	defb 007h,007h,003h,000h,000h,007h,006h,01eh,0e3h,0e3h,0c3h,000h,070h,030h,03ch,000h	; b7d0  ............p0<.
	defb 001h,003h,006h,001h,006h,005h,074h,084h,080h,0c0h,060h,080h,065h,0a5h,02dh,021h	; b7e0  ......t...`.e.-!
	defb 0b4h,0a4h,003h,000h,00ah,004h,03ch,000h,02fh,020h,0c0h,000h,0a0h,050h,028h,016h	; b7f0  ......<./ ...P(.

; ----------------------------------------------------------------------
; DATOS colores_de_los_caracteres: Los colores de los 256 caracteres
;   0xb800..0xc000  (2048 bytes)
DATA_colores_de_los_caracteres:
	defb 041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h	; b800  AAAAAAAAAAAAAAAA
	defb 041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h	; b810  AAAAAAAAAAAAAAAA
	defb 041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h	; b820  AAAAAAAAAAAAAAAA
	defb 041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,001h,041h,041h,041h,041h,041h	; b830  AAAAAAAAAA.AAAAA
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h	; b840  ................
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,001h,0d1h,0d1h,0d1h,0d1h,0d1h	; b850  ................
	defb 0a1h,091h,0a1h,091h,0a1h,091h,0a1h,091h,001h,091h,0a1h,091h,0a1h,091h,0a1h,091h	; b860  ................
	defb 0a1h,091h,0a1h,091h,0a1h,0a1h,0a1h,001h,0a1h,091h,0a1h,091h,0a1h,0a1h,0a1h,001h	; b870  ................
	defb 061h,061h,061h,061h,061h,061h,061h,061h,071h,071h,071h,071h,071h,071h,071h,071h	; b880  aaaaaaaaqqqqqqqq
	defb 061h,061h,061h,061h,061h,061h,061h,061h,071h,071h,071h,071h,071h,071h,071h,071h	; b890  aaaaaaaaqqqqqqqq
	defb 071h,071h,071h,071h,071h,071h,071h,071h,061h,061h,061h,061h,061h,061h,061h,061h	; b8a0  qqqqqqqqaaaaaaaa
	defb 071h,071h,071h,071h,071h,071h,071h,071h,061h,061h,061h,061h,061h,061h,061h,061h	; b8b0  qqqqqqqqaaaaaaaa
	defb 001h,071h,071h,071h,071h,071h,071h,071h,001h,061h,061h,061h,061h,061h,061h,061h	; b8c0  .qqqqqqq.aaaaaaa
	defb 001h,071h,071h,071h,071h,071h,071h,071h,001h,061h,061h,061h,061h,061h,061h,061h	; b8d0  .qqqqqqq.aaaaaaa
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,071h,071h,071h,071h,071h,071h,071h,071h	; b8e0  ........qqqqqqqq
	defb 061h,061h,061h,061h,061h,061h,061h,061h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b8f0  aaaaaaaa........
	defb 0f1h,001h,001h,001h,001h,001h,001h,001h,0f1h,001h,001h,001h,001h,001h,001h,001h	; b900  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; b910  ................
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b920  ................
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b930  ................
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b940  ................
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b950  ................
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b960  ................
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,071h,071h,071h,071h,071h,071h,071h,071h	; b970  ........qqqqqqqq
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b980  ................
	defb 0e4h,0e4h,0e1h,0e1h,061h,0e1h,0e1h,0e1h,04fh,04fh,0f1h,0f1h,061h,0f1h,0f1h,0f1h	; b990  ....a...OO..a...
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b9a0  ................
	defb 04eh,04eh,0e1h,0e1h,061h,0e1h,0e1h,0e1h,04fh,04fh,0f1h,0f1h,061h,0f1h,0f1h,0f1h	; b9b0  NN..a...OO..a...
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b9c0  ................
	defb 0f4h,0f4h,0f1h,0f1h,061h,0f1h,0f1h,0f1h,0e4h,0e4h,0e1h,0e1h,061h,0e1h,0e1h,0e1h	; b9d0  ....a.......a...
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b9e0  ................
	defb 0f4h,0f4h,0f1h,0f1h,061h,0f1h,0f1h,0f1h,0e4h,0e4h,0e1h,0e1h,061h,0e1h,0e1h,0e1h	; b9f0  ....a.......a...
	defb 071h,071h,071h,071h,071h,071h,071h,071h,051h,051h,051h,051h,051h,051h,071h,071h	; ba00  qqqqqqqqQQQQQQqq
	defb 071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,051h,051h,051h	; ba10  qqqqqqqqqqqqqQQQ
	defb 071h,071h,071h,071h,071h,071h,071h,071h,051h,051h,051h,051h,051h,051h,071h,071h	; ba20  qqqqqqqqQQQQQQqq
	defb 071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,051h,051h,001h	; ba30  qqqqqqqqqqqqqQQ.
	defb 051h,051h,051h,051h,051h,051h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h	; ba40  QQQQQQqqqqqqqqqq
	defb 071h,071h,071h,071h,071h,051h,051h,051h,071h,071h,071h,071h,071h,071h,071h,071h	; ba50  qqqqqQQQqqqqqqqq
	defb 051h,051h,051h,051h,051h,051h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h	; ba60  QQQQQQqqqqqqqqqq
	defb 071h,071h,071h,071h,071h,051h,051h,001h,071h,071h,071h,071h,071h,071h,071h,071h	; ba70  qqqqqQQ.qqqqqqqq
	defb 051h,051h,051h,051h,051h,051h,051h,051h,071h,071h,071h,071h,071h,071h,071h,071h	; ba80  QQQQQQQQqqqqqqqq
	defb 051h,051h,051h,071h,001h,051h,051h,051h,071h,071h,071h,071h,001h,071h,071h,071h	; ba90  QQQq.QQQqqqq.qqq
	defb 071h,051h,051h,051h,051h,051h,051h,051h,071h,071h,071h,071h,071h,071h,071h,071h	; baa0  qQQQQQQQqqqqqqqq
	defb 051h,051h,051h,071h,001h,051h,051h,051h,071h,071h,071h,071h,001h,071h,071h,071h	; bab0  QQQq.QQQqqqq.qqq
	defb 071h,071h,071h,071h,071h,071h,071h,071h,051h,051h,051h,051h,051h,051h,051h,051h	; bac0  qqqqqqqqQQQQQQQQ
	defb 071h,071h,071h,071h,001h,071h,071h,071h,051h,051h,051h,071h,001h,051h,051h,051h	; bad0  qqqq.qqqQQQq.QQQ
	defb 071h,071h,071h,071h,071h,071h,071h,071h,071h,051h,051h,051h,051h,051h,051h,051h	; bae0  qqqqqqqqqQQQQQQQ
	defb 071h,071h,071h,071h,001h,071h,071h,071h,051h,051h,051h,071h,001h,051h,051h,051h	; baf0  qqqq.qqqQQQq.QQQ
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,001h,0a1h	; bb00  ................
	defb 0a1h,0a1h,0a1h,071h,071h,071h,071h,071h,0a1h,0a1h,0a1h,051h,051h,051h,051h,051h	; bb10  ...qqqqq...QQQQQ
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,001h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; bb20  ................
	defb 0a1h,0a1h,0a1h,071h,071h,071h,071h,071h,0a1h,0a1h,0a1h,051h,051h,051h,051h,051h	; bb30  ...qqqqq...QQQQQ
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,001h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; bb40  ................
	defb 0a1h,0a1h,0a1h,051h,051h,051h,051h,051h,0a1h,0a1h,0a1h,071h,071h,071h,071h,071h	; bb50  ...QQQQQ...qqqqq
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,001h,0a1h	; bb60  ................
	defb 0a1h,0a1h,0a1h,051h,051h,051h,051h,051h,0a1h,0a1h,0a1h,071h,071h,071h,071h,071h	; bb70  ...QQQQQ...qqqqq
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,01ah,0a1h,0a1h,0a1h,0a1h	; bb80  ................
	defb 0a1h,0a1h,0a1h,0a1h,071h,051h,051h,051h,0a1h,0a1h,0a1h,0a1h,071h,071h,071h,071h	; bb90  ....qQQQ....qqqq
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; bba0  ................
	defb 0a1h,0a1h,0a1h,0a1h,001h,051h,051h,051h,0a1h,0a1h,0a1h,0a1h,001h,071h,071h,071h	; bbb0  .....QQQ.....qqq
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; bbc0  ................
	defb 0a1h,0a1h,0a1h,0a1h,001h,071h,071h,071h,0a1h,0a1h,0a1h,0a1h,001h,051h,051h,051h	; bbd0  .....qqq.....QQQ
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; bbe0  ................
	defb 0a1h,0a1h,0a1h,0a1h,001h,071h,071h,071h,0a1h,0a1h,0a1h,0a1h,001h,051h,051h,051h	; bbf0  .....qqq.....QQQ
	defb 001h,001h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,001h,001h,001h,001h,0c1h,0c1h,0c1h,0c1h	; bc00  ................
	defb 0c1h,0c1h,0c1h,061h,061h,061h,061h,061h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,061h	; bc10  ...aaaaa.......a
	defb 031h,031h,031h,031h,031h,031h,031h,031h,001h,031h,031h,031h,031h,031h,031h,031h	; bc20  11111111.1111111
	defb 031h,031h,031h,031h,031h,031h,061h,001h,031h,031h,031h,031h,031h,031h,061h,001h	; bc30  111111a.111111a.
	defb 021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h	; bc40  !!!!!!!!!!!!!!!!
	defb 021h,021h,021h,021h,021h,021h,081h,001h,021h,021h,021h,021h,021h,001h,081h,001h	; bc50  !!!!!!..!!!!!...
	defb 031h,031h,031h,031h,031h,031h,031h,031h,001h,031h,031h,031h,031h,031h,031h,031h	; bc60  11111111.1111111
	defb 031h,031h,031h,031h,031h,031h,061h,001h,031h,031h,031h,031h,031h,001h,061h,001h	; bc70  111111a.11111.a.
	defb 001h,001h,001h,0d1h,0d1h,0d1h,0d1h,0d1h,001h,001h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h	; bc80  ................
	defb 061h,061h,061h,061h,061h,061h,001h,001h,0d1h,0d1h,0d1h,0d1h,0d1h,061h,001h,001h	; bc90  aaaaaa.......a..
	defb 001h,001h,001h,061h,061h,061h,061h,061h,001h,001h,001h,061h,061h,061h,061h,061h	; bca0  ...aaaaa...aaaaa
	defb 061h,061h,061h,061h,061h,061h,061h,001h,061h,061h,001h,061h,061h,061h,061h,001h	; bcb0  aaaaaaa.aa.aaaa.
	defb 021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h	; bcc0  !!!!!!!!!!!!!!!!
	defb 021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h	; bcd0  !!!!!!!!!!!!!!!!
	defb 021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h	; bce0  !!!!!!!!!!!!!!!!
	defb 021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h	; bcf0  !!!!!!!!!!!!!!!!
	defb 021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h	; bd00  !!!!!!!!!!!!!!!!
	defb 021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h	; bd10  !!!!!!!!!!!!!!!!
	defb 061h,061h,061h,001h,061h,061h,061h,061h,061h,061h,061h,001h,061h,061h,061h,061h	; bd20  aaa.aaaaaaa.aaaa
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; bd30  aaaaaaaaaaaaaaaa
	defb 041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h	; bd40  AAAAAAAAAAAAAAAA
	defb 041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h	; bd50  AAAAAAAAAAAAAAAA
	defb 001h,001h,001h,001h,001h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; bd60  ................
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; bd70  ................
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,001h,001h,001h,001h,0c1h,0c1h,0c1h,0c1h	; bd80  ................
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; bd90  ................
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,06ch,06ch,06ch,061h,061h,061h,061h,061h	; bda0  ........lllaaaaa
	defb 0c1h,0c1h,0c1h,001h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; bdb0  ....aaaaaaaaaaaa
	defb 06ch,06ch,061h,061h,061h,061h,061h,061h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; bdc0  llaaaaaa........
	defb 061h,061h,061h,061h,061h,061h,061h,061h,001h,001h,001h,061h,061h,061h,061h,061h	; bdd0  aaaaaaaa...aaaaa
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h	; bde0  ................
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h	; bdf0  ................
	defb 0a1h,0a1h,0a1h,0a1h,041h,0a1h,041h,041h,0b1h,0b1h,0b1h,0b1h,051h,0a1h,051h,051h	; be00  ....A.AA....Q.QQ
	defb 041h,041h,061h,064h,064h,061h,061h,061h,051h,051h,061h,064h,064h,061h,061h,061h	; be10  AAaddaaaQQaddaaa
	defb 0a1h,0a1h,0a1h,0a1h,041h,0a1h,041h,041h,0b1h,0b1h,0b1h,0b1h,051h,0a1h,051h,051h	; be20  ....A.AA....Q.QQ
	defb 041h,041h,061h,061h,061h,061h,061h,061h,051h,051h,061h,064h,064h,061h,061h,061h	; be30  AAaaaaaaQQaddaaa
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,061h,091h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,061h,091h	; be40  ......a.......a.
	defb 061h,091h,061h,091h,061h,091h,061h,051h,061h,091h,061h,091h,061h,091h,051h,051h	; be50  a.a.a.aQa.a.a.QQ
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,061h,091h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,061h,091h	; be60  ......a.......a.
	defb 061h,091h,061h,091h,061h,091h,051h,051h,061h,091h,061h,091h,061h,091h,061h,051h	; be70  a.a.a.QQa.a.a.aQ
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; be80  aaaaaaaaaaaaaaaa
	defb 061h,061h,041h,041h,0e1h,051h,051h,051h,061h,016h,041h,041h,0e1h,051h,051h,051h	; be90  aaAA.QQQa.AA.QQQ
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; bea0  aaaaaaaaaaaaaaaa
	defb 061h,061h,041h,041h,0e1h,051h,051h,051h,061h,046h,041h,041h,0e1h,051h,051h,001h	; beb0  aaAA.QQQaFAA.QQ.
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h	; bec0  ................
	defb 081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h	; bed0  ................
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,081h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,081h	; bee0  ................
	defb 081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h	; bef0  ................
	defb 0d1h,041h,041h,091h,041h,041h,041h,041h,0d1h,041h,041h,091h,041h,041h,041h,041h	; bf00  .AA.AAAA.AA.AAAA
	defb 041h,041h,04eh,04eh,0e1h,0e1h,041h,041h,041h,041h,04eh,04eh,0e1h,0e1h,041h,041h	; bf10  AANN..AAAANN..AA
	defb 0d1h,041h,041h,091h,041h,041h,041h,041h,0d1h,041h,041h,091h,041h,041h,041h,041h	; bf20  .AA.AAAA.AA.AAAA
	defb 041h,041h,04eh,04eh,0e1h,0e1h,041h,041h,041h,041h,04eh,04eh,0e1h,0e1h,041h,041h	; bf30  AANN..AAAANN..AA
	defb 0c1h,0c1h,0c1h,0a1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0a1h,0c1h,0c1h,0c1h,0c1h	; bf40  ................
	defb 0c1h,0ech,0ech,0c1h,0c1h,0e1h,0e1h,0c1h,0c1h,0ceh,0ceh,0c1h,0c1h,0e1h,0e1h,0c1h	; bf50  ................
	defb 0c1h,0c1h,0c1h,0a1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0a1h,0c1h,0c1h,0c1h,0c1h	; bf60  ................
	defb 0c1h,0ceh,0ceh,0c1h,0c1h,0e1h,0e1h,0c1h,0c1h,0ceh,0ech,0c1h,0c1h,0e1h,0e1h,0c1h	; bf70  ................
	defb 0d1h,0d1h,0d1h,001h,061h,061h,061h,0d1h,0d1h,0d1h,0d1h,001h,061h,061h,061h,0d1h	; bf80  ....aaa.....aaa.
	defb 0d1h,0d1h,051h,051h,051h,051h,0d1h,0d1h,0d1h,0d1h,051h,051h,051h,051h,0d1h,0d1h	; bf90  ..QQQQ....QQQQ..
	defb 0d1h,0d1h,0d1h,001h,061h,0a1h,061h,0d1h,0d1h,0d1h,0d1h,001h,061h,0a1h,061h,0d1h	; bfa0  ....a.a.....a.a.
	defb 0d1h,0d1h,051h,051h,051h,051h,0d1h,0d1h,0d1h,0d1h,051h,051h,051h,051h,0d1h,0d1h	; bfb0  ..QQQQ....QQQQ..
	defb 041h,041h,041h,081h,041h,041h,041h,041h,041h,041h,041h,081h,041h,041h,041h,041h	; bfc0  AAA.AAAAAAA.AAAA
	defb 041h,041h,041h,0a1h,001h,041h,041h,041h,041h,041h,041h,0a1h,041h,041h,041h,001h	; bfd0  AAA..AAAAAA.AAA.
	defb 041h,041h,041h,081h,041h,041h,041h,041h,041h,041h,041h,081h,041h,041h,041h,041h	; bfe0  AAA.AAAAAAA.AAAA
	defb 041h,041h,041h,001h,041h,041h,041h,001h,041h,041h,041h,001h,041h,041h,041h,041h	; bff0  AAA.AAA.AAA.AAAA
