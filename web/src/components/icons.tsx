import type { ReactNode, SVGProps } from "react";

function Icon({ children, ...p }: SVGProps<SVGSVGElement> & { children: ReactNode }) {
  return (
    <svg
      viewBox="0 0 24 24"
      width="20"
      height="20"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.8"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      {...p}
    >
      {children}
    </svg>
  );
}
type P = SVGProps<SVGSVGElement>;

export const IconDay = (p: P) => (
  <Icon {...p}><rect x="3" y="4.5" width="18" height="16" rx="3" /><path d="M3 9.5h18M8 3v3M16 3v3" /></Icon>
);
export const IconSearch = (p: P) => (<Icon {...p}><circle cx="11" cy="11" r="6.5" /><path d="m20 20-4-4" /></Icon>);
export const IconExport = (p: P) => (<Icon {...p}><path d="M12 3v12m0 0-4-4m4 4 4-4M4 17v2a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-2" /></Icon>);
export const IconKey = (p: P) => (<Icon {...p}><circle cx="8" cy="15" r="4" /><path d="m11 12 8-8m-3 3 3 3m-6-6 2 2" /></Icon>);
export const IconPulse = (p: P) => (<Icon {...p}><path d="M3 12h4l2.5-6 4 12 2.5-6H21" /></Icon>);
export const IconLogout = (p: P) => (<Icon {...p}><path d="M9 4H6a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h3M16 8l4 4-4 4M20 12H9" /></Icon>);
export const IconCopy = (p: P) => (<Icon {...p}><rect x="9" y="9" width="11" height="11" rx="2" /><path d="M5 15V6a2 2 0 0 1 2-2h9" /></Icon>);
export const IconCheck = (p: P) => (<Icon {...p}><path d="m5 12.5 4.5 4.5L19 7.5" /></Icon>);
export const IconAlert = (p: P) => (<Icon {...p}><path d="M12 3 2.5 20h19L12 3Z" /><path d="M12 10v4.5M12 17.5v.01" /></Icon>);
export const IconBug = (p: P) => (<Icon {...p}><rect x="7" y="8" width="10" height="12" rx="5" /><path d="M9 8a3 3 0 0 1 6 0M3 13h4m10 0h4M4.5 6.5 8 9m11.5-2.5L16 9M4.5 19.5 8 17m11.5 2.5L16 17" /></Icon>);
export const IconRefresh = (p: P) => (<Icon {...p}><path d="M20 11a8 8 0 0 0-14.5-4M4 4v4h4M4 13a8 8 0 0 0 14.5 4M20 20v-4h-4" /></Icon>);
export const IconChevronLeft = (p: P) => (<Icon {...p}><path d="m14.5 6-6 6 6 6" /></Icon>);
export const IconChevronRight = (p: P) => (<Icon {...p}><path d="m9.5 6 6 6-6 6" /></Icon>);
export const IconMic = (p: P) => (<Icon {...p}><rect x="9" y="3" width="6" height="11" rx="3" /><path d="M5.5 11.5a6.5 6.5 0 0 0 13 0M12 18v3" /></Icon>);
export const IconClock = (p: P) => (<Icon {...p}><circle cx="12" cy="12" r="9" /><path d="M12 7v5l3 2" /></Icon>);
export const IconDownload = (p: P) => (<Icon {...p}><path d="M12 4v11m0 0-4-4m4 4 4-4M5 20h14" /></Icon>);
export const IconX = (p: P) => (<Icon {...p}><path d="m6 6 12 12M18 6 6 18" /></Icon>);
export const IconEye = (p: P) => (<Icon {...p}><path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12Z" /><circle cx="12" cy="12" r="3" /></Icon>);
export const IconPlay = (p: P) => (<Icon {...p} fill="currentColor"><path d="M8 5.5v13l11-6.5-11-6.5Z" /></Icon>);
export const IconWave = (p: P) => (<Icon {...p}><path d="M4 10v4M8 6v12M12 3v18M16 7v10M20 10v4" /></Icon>);
