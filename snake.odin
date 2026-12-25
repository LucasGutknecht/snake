package main

import "core:os"
import rl "vendor:raylib"

// Configs
ALTURA :: 900
LARGURA :: 900
TITULO :: "Snake Game"
FPS :: 60
SQUARE_SIZE :: 31
OFFSET: rl.Vector2
SNAKE_LENGHT :: 256
COUNTER_TAIL:= 1
FRAME_COUNTER := 0

// Estados do game
GAME_OVER := false
PAUSE := false
ALLOW_MOVE := false

// Keyboard keys:  Acesso ao enum KeyboardKey -> Ver definicao em raylib.odin
pause_key := rl.KeyboardKey.P

Snake :: struct {
	lenght: rl.Vector2,
	movement_direction: string,
	position: [2]f32,
	color: rl.Color,
	velocidade: rl.Vector2
}

Comida :: struct {
	position: [2]f32,
	tamanho: [2]f32,
	ativo: bool,
	color: rl.Color,
	size : rl.Vector2
}

snake: [SNAKE_LENGHT]Snake
snakePosition: [SNAKE_LENGHT]rl.Vector2
comida: Comida

inicia_game :: proc(){
	FRAME_COUNTER = 0
	GAME_OVER = false
	PAUSE = false
	
	COUNTER_TAIL = 1
	ALLOW_MOVE = false
	
	
	OFFSET.x = LARGURA % SQUARE_SIZE
	OFFSET.y = ALTURA % SQUARE_SIZE
	
	for &snake_tamanho_inicial, i in snake[:SNAKE_LENGHT] {
		snake_tamanho_inicial.position = { OFFSET.x/2, OFFSET.y/2 }
		snake_tamanho_inicial.lenght = {SQUARE_SIZE, SQUARE_SIZE}
		snake_tamanho_inicial.velocidade = {SQUARE_SIZE, 0}
		
		if i == 0 {
			snake_tamanho_inicial.color = rl.DARKBLUE
		} else { 
			snake_tamanho_inicial.color = rl.BLUE 
		}
	}
	
	for i := 0; i < SNAKE_LENGHT; i += 1 {
		snakePosition[i] = {0.0, 0.0}
	}
	
	comida.tamanho = {SQUARE_SIZE, SQUARE_SIZE}
	comida.color = rl.SKYBLUE
	comida.ativo = false
}

atualizar_game :: proc(){
	if !GAME_OVER {
		if rl.IsKeyPressed(pause_key) {
			PAUSE = !PAUSE			
		}
		if !PAUSE {
			// Definindo os controles do player
			
			// condicao 1: Se tecla direita + condicao 2: Se a velocidade X da cobra é 0 (Cima, baixo ou parada) + Condicao 3: Nao existe nada impedindo o movimento
			if rl.IsKeyPressed(rl.KeyboardKey.RIGHT) && (snake[0].velocidade.x == 0) && ALLOW_MOVE {
				// Faz andar em X e nao mais em Y
				snake[0].velocidade = {SQUARE_SIZE, 0}
				// Espere a cobra andar! Tchê!
				ALLOW_MOVE = false
			}
			
			if rl.IsKeyPressed(rl.KeyboardKey.LEFT) && (snake[0].velocidade.x == 0) && ALLOW_MOVE {
				snake[0].velocidade = { -SQUARE_SIZE, 0}
				ALLOW_MOVE = false
			}
			
			if rl.IsKeyPressed(rl.KeyboardKey.UP) && (snake[0].velocidade.y == 0) && ALLOW_MOVE {
				snake[0].velocidade = {0, -SQUARE_SIZE}
				ALLOW_MOVE = false
			}
			
			if rl.IsKeyPressed(rl.KeyboardKey.DOWN) && (snake[0].velocidade.y == 0) && ALLOW_MOVE {
				snake[0].velocidade = {0, SQUARE_SIZE}
				ALLOW_MOVE = false
			}
			
			// Movimentando a cobra... Lá ele!
			for i := 0; i < COUNTER_TAIL; i +=1 {
				snakePosition[i] = snake[i].position
			}
			
			if (FRAME_COUNTER % 5) == 0 {
				for i :=0; i < COUNTER_TAIL; i += 1 {
					if i == 0 {
						snake[0].position.x += snake[0].velocidade.x
						snake[0].position.y += snake[0].velocidade.y
						ALLOW_MOVE = true
					} else {
						snake[i].position = snakePosition[i-1]
					}
				}
			}
		
			if ((snake[0].position.x) > (LARGURA - OFFSET.x)) || ((snake[0].position.y) > (ALTURA - OFFSET.y)) || ((snake[0].position.x < 0) || (snake[0].position.y < 0)) {
            	GAME_OVER = true
            }
			
			// Colisão em si mesmo
			for i :=1; i < COUNTER_TAIL; i += 1 {
				if (snake[0].position.x == snake[i].position.x) && (snake[0].position.y == snake[i].position.y) {
					GAME_OVER = true
				}
			}
			
			// Calculando a posicao da comida
			if !comida.ativo {
				comida.ativo = true
				comida.position = {f32(rl.GetRandomValue(0, (LARGURA/SQUARE_SIZE) - 1))*SQUARE_SIZE + OFFSET.x/2, f32(rl.GetRandomValue(0, (ALTURA/SQUARE_SIZE)-1))*SQUARE_SIZE + OFFSET.y/2 }
				
				for i := 0; i < COUNTER_TAIL; i += 1 {
					if comida.position == snake[i].position {
						comida.position = {f32(rl.GetRandomValue(0, (LARGURA/SQUARE_SIZE) - 1))*SQUARE_SIZE + OFFSET.x/2, f32(rl.GetRandomValue(0, (ALTURA/SQUARE_SIZE)-1))*SQUARE_SIZE + OFFSET.y/2 }
						// Confere a cobra toda de novo: o i += 1 do for leva o i para 0
						i = -1
					}
				}
			}
			
			// Colisao
			if (snake[0].position.x < (comida.position.x + comida.tamanho.x) && (snake[0].position.x + snake[0].lenght.x) > comida.position.x) &&
                (snake[0].position.y < (comida.position.y + comida.tamanho.y) && (snake[0].position.y + snake[0].lenght.y) > comida.position.y) {
                
                if COUNTER_TAIL < SNAKE_LENGHT {
                    snake[COUNTER_TAIL].position = snakePosition[COUNTER_TAIL - 1];
                    COUNTER_TAIL += 1
                }
                comida.ativo = false
            }
            
            FRAME_COUNTER += 1
		}
	} else {
		if rl.IsKeyPressed(rl.KeyboardKey.ENTER) {
			inicia_game()
			GAME_OVER = false
		}
	}
}

desenhar_game :: proc() {
		rl.BeginDrawing()
			rl.ClearBackground(rl.RAYWHITE)
			if !GAME_OVER {
				//Linhas
				for  i:f32= 0; i < LARGURA/SQUARE_SIZE + 1; i += 1{
					rl.DrawLineV({SQUARE_SIZE*i + OFFSET.x/2, OFFSET.y/2}, {SQUARE_SIZE*i + OFFSET.x/2, ALTURA - OFFSET.y/2}, rl.RAYWHITE)
				}
				// Colunas
				for i:f32= 0; i < LARGURA/SQUARE_SIZE + 1; i += 1{
					rl.DrawLineV({OFFSET.x/2, SQUARE_SIZE*i + OFFSET.y/2}, {LARGURA - OFFSET.x/2, SQUARE_SIZE*i + OFFSET.y/2}, rl.RAYWHITE)					
				}
				
				// snake
				for segment in snake[:COUNTER_TAIL] {
 				   rl.DrawRectangleV(segment.position, segment.lenght, segment.color)
				}
				
				// comida a ser consumida
				rl.DrawRectangleV(comida.position, comida.tamanho, comida.color)
				
				if PAUSE {
					PAUSE_MESSAGE :: "GAME PAUSED"
					rl.DrawText(PAUSE_MESSAGE, LARGURA/2 - rl.MeasureText(PAUSE_MESSAGE, 40)/2, ALTURA/2 - 40, 40, rl.GRAY)	
				}
				
			} else {
				GAME_OVER_MESSAGE :: "PRESS [ENTRER] TO PLAY AGAIN"
				rl.DrawText(GAME_OVER_MESSAGE, rl.GetScreenWidth()/2 - rl.MeasureText(GAME_OVER_MESSAGE, 20)/2, rl.GetScreenHeight()/2 - 50, 20, rl.GRAY)
			}
		rl.EndDrawing()	
}

atualizar_desenhar_game :: proc () {
	atualizar_game()
	desenhar_game()
}

main :: proc() {
	rl.InitWindow(LARGURA, ALTURA, TITULO)
	
	inicia_game()
	
	rl.SetTargetFPS(60)
	
 	for !rl.WindowShouldClose() {
 		atualizar_desenhar_game()
 	}
 	
 	rl.CloseWindow()
}