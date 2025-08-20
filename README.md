# Simulação do Efeito Slutsky vs Processos Yule

Este projeto demonstra a diferença fundamental entre dois tipos de processos estocásticos que podem gerar padrões cíclicos aparentes:

1. **Processos Yule (AR(2))** - Ciclos endógenos com raízes complexas
2. **Efeito Slutsky (MA)** - Ciclos emergentes do alisamento de ruído branco

## 📊 O que é simulado

### Processo AR(2) (Yule)
```
xₜ = ϕ₁ xₜ₋₁ + ϕ₂ xₜ₋₂ + εₜ
```
- **Ciclos endógenos**: A estrutura cíclica é intrínseca ao modelo
- **Raízes complexas**: Com módulo r < 1 para estacionariedade
- **Parametrização**: ϕ₁ = 2r·cos(θ), ϕ₂ = -r²

### Processo MA (Slutsky)
```
yₜ = (1/q) Σᵢ₌₀^(q-1) uₜ₋ᵢ
```
- **Ciclos aparentes**: Emergem do alisamento estatístico
- **Média móvel**: De ruído branco puro
- **Efeito visual**: Ondas suaves sem estrutura cíclica real

## 🎬 Animação

O script gera uma animação comparativa mostrando:
- **Janela deslizante** de 240 passos por frame
- **Duração**: ~53 segundos (1600 frames a 30fps)
- **Séries**: 2400 pontos temporais cada

## 🔧 Requisitos

```julia
] add GLMakie Random Statistics Printf
```

Também é necessário ter `ffmpeg` instalado para gerar o vídeo MP4.

## 🚀 Como executar

```bash
julia slutsky_yule_animation.jl
```

O vídeo será salvo como `slutsky_yule.mp4`.

## ⚙️ Parâmetros configuráveis

- **r**: Persistência dos pseudo-ciclos AR(2) (padrão: 0.985)
- **P**: Período alvo dos ciclos (padrão: 48)
- **q**: Janela da média móvel (padrão: 25)
- **T**: Comprimento das séries (padrão: 2400)

## 📈 Insights teóricos

- **AR(2)**: Nunca produz ciclos perfeitos devido ao ruído εₜ
- **Slutsky**: Ciclos mais "limpos" visualmente com q grande
- **Diferença chave**: Endógeno vs. emergente da soma estatística

## 📝 Referências

- Yule, G.U. (1927) - Processos autorregressivos
- Slutsky, E. (1927) - Efeito de alisamento em séries temporais