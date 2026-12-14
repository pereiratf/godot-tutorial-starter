using Godot;

public partial class Player : CharacterBody3D
{
    [Export] public float Speed = 5f;    // metros/segundo
    [Export] public float Gravity = 20f; // metros/segundo²; no 3D o Y aponta para CIMA

    private Vector3 _velocity;

    public override void _PhysicsProcess(double delta)
    {
        _velocity = Velocity;  // relê o estado que o MoveAndSlide resolveu

        // 1. Gravidade só no ar: puxa o Y para baixo (negativo)
        if (!IsOnFloor())
            _velocity.Y -= Gravity * (float)delta;

        // 2. Movimento horizontal: -1 (esquerda) .. 1 (direita), só no eixo X
        float direction = Input.GetAxis("move_left", "move_right");
        _velocity.X = direction * Speed;

        Velocity = _velocity;  // grava de volta
        MoveAndSlide();        // move o corpo e resolve as colisões
    }
}
