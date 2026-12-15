"use client";

import { useState } from "react";

/** Starts capped to a thumbnail height so a tall full-page screenshot doesn't dominate the article — click toggles it back to full size. */
export function ArticleImage({ src, alt, caption }: { src: string; alt: string; caption?: string | null }) {
  const [expanded, setExpanded] = useState(false);

  return (
    <figure className="flex flex-col gap-1">
      <button type="button" onClick={() => setExpanded((e) => !e)} className="w-fit cursor-pointer border-0 bg-transparent p-0 text-left">
        {/* eslint-disable-next-line @next/next/no-img-element -- signed Storage URL, not an optimizable static asset */}
        <img src={src} alt={alt} className={expanded ? "max-w-full rounded-md border" : "max-h-56 w-auto max-w-full rounded-md border object-contain object-left"} />
      </button>
      {caption && <figcaption className="text-muted-foreground text-xs">{caption}</figcaption>}
    </figure>
  );
}
