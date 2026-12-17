import { useState } from 'react';
import { PageIntro } from '../components/common/PageIntro';
import { corporateEmail, externalLinks } from '../data/links';
import { useDocumentMeta } from '../hooks/useDocumentMeta';

export function ContactPage() {
  const [status, setStatus] = useState('');
  useDocumentMeta('Contact | Divinityx Enterprises LLC', 'Corporate and business partnership inquiries for Divinityx Enterprises LLC.');

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(corporateEmail);
      setStatus('Email address copied.');
    } catch {
      setStatus('Unable to copy the email address. Please select and copy it manually.');
    }
  };

  return (
    <>
      <PageIntro eyebrow="Corporate contact" title="Connect with Divinityx." copy="For business partnerships, enterprise-level inquiries, and portfolio questions, contact the executive office." />
      <section className="contact-card">
        <img src="/assets/brand/divinityx-enterprises-emblem.webp" alt="" width="600" height="600" loading="eager" fetchPriority="high" className="h-20 w-20 shrink-0 object-contain" />
        <div className="min-w-0">
          <p className="eyebrow">Divinityx Enterprises LLC</p>
          <h2 className="mt-3 font-heading text-3xl text-champagne">Executive Office</h2>
          <p className="mt-2 text-sm text-ivory/75">Louisville, Kentucky</p>
          <div className="mt-6 flex flex-wrap items-center gap-3">
            <a href={externalLinks.legalEmail} className="button button--gold break-all">{corporateEmail}</a>
            <button type="button" onClick={copy} className="button">Copy email</button>
            <span role="status" aria-live="polite" className="text-sm text-champagne">{status}</span>
          </div>
        </div>
      </section>
      <section className="enterprise-band">
        <h2 className="font-heading text-3xl text-champagne">Business partnerships</h2>
        <p className="mt-4 max-w-2xl text-ivory/75">Contact us to discuss commercial collaboration, licensing, product development, and strategic opportunities within the Divinityx enterprise portfolio.</p>
        <a href={externalLinks.partnershipEmail} className="button button--gold mt-6">Send a partnership inquiry</a>
      </section>
    </>
  );
}
