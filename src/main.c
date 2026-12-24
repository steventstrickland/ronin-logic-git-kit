#include "raylib.h"

#define VIRTUAL_W 320
#define VIRTUAL_H 240
#define FIXED_DT  (1.0 / 120.0)

typedef struct {
    float x;
    float y;
    float vx;
    float vy;
    unsigned long tick;
} SimState;

typedef struct {
    float x;
    float y;
    unsigned long tick;
} RenderSnapshot;

static void sim_step(SimState *s, float dt) {
    if (IsKeyDown(KEY_RIGHT) || IsKeyDown(KEY_D)) s->vx = 90.0f;
    else if (IsKeyDown(KEY_LEFT) || IsKeyDown(KEY_A)) s->vx = -90.0f;
    else s->vx = 0.0f;

    if (IsKeyDown(KEY_DOWN) || IsKeyDown(KEY_S)) s->vy = 90.0f;
    else if (IsKeyDown(KEY_UP) || IsKeyDown(KEY_W)) s->vy = -90.0f;
    else s->vy = 0.0f;

    s->x += s->vx * dt;
    s->y += s->vy * dt;

    if (s->x < 8.0f) s->x = 8.0f;
    if (s->x > (float)(VIRTUAL_W - 8)) s->x = (float)(VIRTUAL_W - 8);
    if (s->y < 8.0f) s->y = 8.0f;
    if (s->y > (float)(VIRTUAL_H - 8)) s->y = (float)(VIRTUAL_H - 8);

    s->tick++;
}

int main(void) {
    const int win_w = 960;
    const int win_h = 720;

    InitWindow(win_w, win_h, "Forge Ronin Studio - Katana (C99)");
    SetTargetFPS(120);

    RenderTexture2D fb = LoadRenderTexture(VIRTUAL_W, VIRTUAL_H);
    SetTextureFilter(fb.texture, TEXTURE_FILTER_POINT);

    SimState sim = { VIRTUAL_W * 0.5f, VIRTUAL_H * 0.5f, 0.0f, 0.0f, 0UL };
    double accumulator = 0.0;

    while (!WindowShouldClose()) {
        double frame_dt = (double)GetFrameTime();
        if (frame_dt > 0.1) frame_dt = 0.1;
        accumulator += frame_dt;

        while (accumulator >= FIXED_DT) {
            sim_step(&sim, (float)FIXED_DT);
            accumulator -= FIXED_DT;
        }

        RenderSnapshot snap = { sim.x, sim.y, sim.tick };

        BeginTextureMode(fb);
            ClearBackground((Color){ 10, 12, 14, 255 });

            for (int gx = 0; gx < VIRTUAL_W; gx += 32) {
                DrawLine(gx, 0, gx, VIRTUAL_H, (Color){ 28, 34, 38, 255 });
            }
            for (int gy = 0; gy < VIRTUAL_H; gy += 32) {
                DrawLine(0, gy, VIRTUAL_W, gy, (Color){ 28, 34, 38, 255 });
            }

            DrawRectangle((int)snap.x - 8, (int)snap.y - 8, 16, 16, (Color){ 216, 255, 20, 255 });

            DrawText("KATANA // 120HZ C99", 8, 8, 10, RAYWHITE);
            DrawText("WASD / ARROWS", 8, VIRTUAL_H - 16, 10, (Color){ 140, 150, 155, 255 });
        EndTextureMode();

        BeginDrawing();
            ClearBackground(BLACK);
            Rectangle src_rect = { 0.0f, 0.0f, (float)fb.texture.width, -(float)fb.texture.height };
            Rectangle dst_rect = { 0.0f, 0.0f, (float)GetScreenWidth(), (float)GetScreenHeight() };
            DrawTexturePro(fb.texture, src_rect, dst_rect, (Vector2){ 0.0f, 0.0f }, 0.0f, WHITE);
        EndDrawing();
    }

    UnloadRenderTexture(fb);
    CloseWindow();
    return 0;
}
