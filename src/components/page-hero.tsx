import Image from "next/image";
import type { ReactNode } from "react";

type PageHeroProps = {
  /**
   * Conteúdo do hero — tipicamente:
   *   <p className="text-xs ...">eyebrow</p>
   *   <h1 className="text-4xl ...">título</h1>
   *   <p>texto introdutório</p>
   */
  children: ReactNode;
  /**
   * Padding vertical — padrão alto (py-20 md:py-28) para respiro editorial.
   */
  className?: string;
};

/**
 * Hero reutilizável para páginas intermediárias (sobre, atendimento, livro,
 * caixa-de-ferramentas, saúde-mental) — VERSÃO TURQUESA.
 *
 * Visual: mesma paisagem quente da home (hero-fundo.svg), com overlay em
 * --background (from-background/45 → to-background/90) que dá contraste aos
 * títulos em text-foreground e à ênfase em text-primary (turquesa).
 *
 * Por que NÃO usa hero-paginas.svg (starfield): o turquesa é uma versão de
 * paisagem quente, não de céu estrelado (esse tratamento é só do índigo/lilás).
 * O hero-paginas.svg sequer existe no turquesa, e títulos em text-background
 * ficariam invisíveis. Aqui usamos o hero-fundo.svg (que já existe) + o mesmo
 * overlay da home, deixando as páginas intermediárias coerentes com a home.
 *
 * As páginas devem usar text-foreground nos títulos e text-primary na ênfase
 * (NÃO text-background / text-accent).
 */
export function PageHero({ children, className = "" }: PageHeroProps) {
  return (
    <section className="relative overflow-hidden border-b border-border">
      <div className="absolute inset-0">
        {/* Imagem de fundo: mesma paisagem quente da home */}
        <Image
          src="/hero-fundo.svg"
          alt=""
          fill
          className="object-cover"
          sizes="100vw"
          priority
        />
        {/* Overlay em --background — dá contraste aos títulos (text-foreground) */}
        <div className="absolute inset-0 bg-gradient-to-b from-background/45 via-background/65 to-background/90" />
        {/* Tint turquesa sutil — unidade com a paleta primary */}
        <div className="absolute inset-0 bg-gradient-to-tr from-primary/10 via-transparent to-primary/5" />
        {/* Orbs decorativos — luz turquesa nas extremidades (sem verde) */}
        <div
          className="absolute -top-20 -right-20 w-[24rem] h-[24rem] rounded-full bg-primary/12 blur-3xl pointer-events-none"
          aria-hidden="true"
        />
        <div
          className="absolute -bottom-24 -left-20 w-[22rem] h-[22rem] rounded-full bg-primary/10 blur-3xl pointer-events-none"
          aria-hidden="true"
        />
      </div>

      <div className={`relative mx-auto max-w-5xl px-6 lg:px-8 py-20 md:py-28 ${className}`}>
        {children}
      </div>
    </section>
  );
}
