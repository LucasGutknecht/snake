package main

import "core:os"
import rl "vendor:raylib"

ALTURA :: 900
LARGURA :: 900
TITULO :: "Snake Game"
FPS :: 60

snake :: struct {
	lenght: int,
	movement_direction: string,
	body_position: [2]int	 
}

desenhar_field_grid :: proc(lines: int, cols: int) {
	
}

random_initial_poisition :: proc() -> [2]int {
	return {2,2}
}

main :: proc() {
	rl.InitWindow(LARGURA, ALTURA, TITULO)
	rl.SetTargetFPS(60)
	
 	for !rl.WindowShouldClose() {
 		rl.BeginDrawing()
 		rl.ClearBackground(rl.RAYWHITE)
 		rl.DrawText("Hello Vikings!", 190, 200, 20, rl.LIGHTGRAY)
 		rl.EndDrawing()
 	}
 	rl.CloseWindow()
}