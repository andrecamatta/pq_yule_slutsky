# =====================================================================
# Animação do "Efeito Slutsky": Yule (AR(2)) vs Slutsky (MA de ruído)
# Backend: GLMakie (recomendado p/ animações)
# Requisitos:
#   ] add GLMakie Random Statistics Printf
#   • ffmpeg disponível no PATH para salvar .mp4
# Saída: "slutsky_yule.mp4"
# =====================================================================

using GLMakie
using Random, Statistics, Printf

GLMakie.activate!()

# -------------------------
# Configuração (ajuste aqui)
# -------------------------
Random.seed!(2025)

T          = 2400          # comprimento total das séries
σϵ         = 1.0           # desvio-padrão do ruído branco
win        = 240           # janela visível (nº de passos mostrados por frame)
fps        = 30            # frames por segundo do vídeo
max_frames = 1600          # nº de frames (≈ duração da animação)
outfile    = "slutsky_yule.mp4"

# ---- AR(2) (Yule) ----
# Parametrização por (r, P) para criar pseudo-ciclos:
r = 0.985                   # persistência (0.97–0.995 dá ondas fortes)
P = 48.0                    # período "alvo" (em passos)
θ  = 2π / P
φ1 =  2r*cos(θ)
φ2 = -r^2                   # raízes complexas com módulo r -> estacionário para r<1

# ---- MA (Slutsky) ----
q = 25                      # janela da média móvel (↑q => ondas mais suaves)

# -------------------------
# Geração das séries
# -------------------------
# Yule (AR(2))
ϵ_yule = σϵ .* randn(T)
x = zeros(Float64, T)
x[1] = 0.0; x[2] = 0.0
for t in 3:T
    x[t] = φ1*x[t-1] + φ2*x[t-2] + ϵ_yule[t]
end

# Slutsky (MA de ruído branco puro via média móvel)
u  = σϵ .* randn(T)
cs = cumsum(vcat(0.0, u))            # prefix-sum p/ média móvel O(1)
y  = similar(u)
for t in 1:T
    a = max(1, t - q + 1)
    y[t] = (cs[t+1] - cs[a]) / (t - a + 1)
end

# -------------------------
# Preparação da figura
# -------------------------
fig = Figure(resolution = (1300, 700), fontsize = 14)

ax1 = Axis(fig[1, 1],
    title  = "Yule (AR(2)) — Ciclos endógenos + ruído",
    xlabel = "tempo", ylabel = "xₜ"
)
ax2 = Axis(fig[1, 2],
    title  = "Slutsky (MA) — Ciclos da soma/alisamento de choques",
    xlabel = "tempo", ylabel = "yₜ"
)

# Fixar limites de y para evitar auto-rescale a cada frame (mais suave)
lo1, hi1 = quantile(x, (0.01, 0.99))
lo2, hi2 = quantile(y, (0.01, 0.99))
marg1 = 0.25*(hi1 - lo1 + 1e-6)
marg2 = 0.25*(hi2 - lo2 + 1e-6)
ylims!(ax1, lo1 - marg1, hi1 + marg1)
ylims!(ax2, lo2 - marg2, hi2 + marg2)

# Observables (dados da janela deslizante)
tobs = Observable(1:win)
xobs = Observable(x[1:win])
yobs = Observable(y[1:win])

# Traços
lines!(ax1, tobs, xobs, linewidth = 2)
lines!(ax2, tobs, yobs, linewidth = 2)

# Linha zero de referência
hlines!(ax1, [0.0], color = (:gray, 0.4), linewidth = 1)
hlines!(ax2, [0.0], color = (:gray, 0.4), linewidth = 1)

# Anotações (parâmetros)
Label(fig[2, 1], "xₜ = ϕ₁ xₜ₋₁ + ϕ₂ xₜ₋₂ + ϵₜ", fontsize = 14, tellwidth = false)
Label(fig[3, 1], @sprintf("ϕ₁ = %.3f, ϕ₂ = %.3f  |  r = %.3f, P ≈ %.1f", φ1, φ2, r, P), fontsize = 12, tellwidth = false)
Label(fig[2, 2], @sprintf("MA(%d) de ruído branco", q), fontsize = 14, tellwidth = false)
Label(fig[3, 2], "yₜ = média dos últimos q choques", fontsize = 12, tellwidth = false)

# -------------------------
# Animação (janela deslizante)
# -------------------------
first_frame = win
last_frame  = min(T, first_frame + max_frames - 1)

record(fig, outfile, first_frame:last_frame; framerate = fps) do t
    rng = (t - win + 1):t
    tobs[] = 1:win
    xobs[] = x[rng]
    yobs[] = y[rng]
end

println()
println("✔ Vídeo salvo em: $(abspath(outfile))")
println("Dicas:")
println(" - ↑r (ex.: 0.99) → pseudo-ciclos mais persistentes no AR(2).")
println(" - Ajuste P (ex.: 32, 64) → período alvo dos pseudo-ciclos.")
println(" - ↑q (ex.: 40–60) → ondas mais suaves/cíclicas no efeito Slutsky.")