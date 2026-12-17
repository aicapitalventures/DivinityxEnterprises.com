import { Link } from 'react-router-dom';
import { corporateEmail, externalLinks } from '../../data/links';

export function SiteFooter() {
  return (
    <footer className="relative mt-16 border-t border-crest/20 bg-black/35">
      <div className="mx-auto grid max-w-7xl gap-8 px-4 py-10 md:grid-cols-[1.2fr_.8fr_1fr] md:px-8">
        <div className="flex items-start gap-4">
          <img src="/assets/brand/divinityx-enterprises-emblem.webp" alt="" width="600" height="600" loading="lazy" className="h-12 w-12 shrink-0 object-contain opacity-95" />
          <div><p className="font-heading text-lg text-champagne">Divinityx Enterprises LLC</p><p className="mt-2 max-w-sm text-sm text-ivory/65">The legal, operating, intellectual-property, and governance foundation behind a coordinated enterprise.</p></div>
        </div>
        <div><p className="eyebrow">Explore</p><ul className="mt-3 space-y-2 text-sm text-ivory/75"><li><Link to="/ecosystem">Companies &amp; Brands</Link></li><li><Link to="/about">About</Link></li><li><Link to="/contact">Contact</Link></li></ul></div>
        <div><p className="eyebrow">Executive Office</p><p className="mt-3 text-sm text-ivory/75">Louisville, Kentucky</p><a href={externalLinks.legalEmail} className="mt-1 inline-block break-all text-sm text-champagne">{corporateEmail}</a></div>
      </div>
      <div className="mx-auto max-w-7xl border-t border-crest/15 px-4 py-6 text-xs leading-relaxed text-ivory/65 md:px-8">
        <p>Divinityx Publishing Company, Artificial Intelligence Capital Ventures, and Carfixd Automotive are registered assumed names of Divinityx Enterprises LLC. Other names displayed on this website may identify programs, platforms, systems, media properties, mission initiatives, or developing ventures and are not represented as separate legal entities unless expressly stated.</p>
        <p className="mt-3">© 2026 Divinityx Enterprises LLC. All rights reserved.</p>
      </div>
    </footer>
  );
}
