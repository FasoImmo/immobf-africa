import { Box, Button } from "@mui/material";
import AndroidIcon from "@mui/icons-material/Android";

// Interrupteur unique pour Google Play, utilisé par l'accueil, /download et le JSON-LD.
// Tant que l'app est en validation : badge grisé non cliquable « Bientôt sur Google Play ».
// Une fois l'app publiée : définir NEXT_PUBLIC_GOOGLE_PLAY_LIVE=true dans Vercel
// (ou passer la valeur par défaut ci-dessous à true), puis redéployer.
export const GOOGLE_PLAY_LIVE = process.env.NEXT_PUBLIC_GOOGLE_PLAY_LIVE === "true";

export const GOOGLE_PLAY_URL =
  process.env.NEXT_PUBLIC_ANDROID_URL || "https://play.google.com/store/apps/details?id=africa.immobf.app";

// liveLabel : texte du vrai bouton ; soonLabel : texte du badge ;
// buttonProps : props MUI du vrai bouton (variant, size, sx) ; soonSx : style du badge.
export default function GooglePlayButton({ liveLabel = "Google Play", soonLabel, buttonProps = {}, soonSx = {} }) {
  if (GOOGLE_PLAY_LIVE) {
    return (
      <Button
        variant="contained"
        startIcon={<AndroidIcon />}
        href={GOOGLE_PLAY_URL}
        target="_blank"
        rel="noopener noreferrer"
        {...buttonProps}
      >
        {liveLabel}
      </Button>
    );
  }

  return (
    <Box
      component="span"
      aria-disabled="true"
      sx={{
        display: "inline-flex", alignItems: "center", gap: 1,
        px: 4, py: 1.5, borderRadius: 1, fontWeight: 700,
        fontSize: "0.9375rem", cursor: "default", userSelect: "none",
        ...soonSx,
      }}
    >
      <AndroidIcon fontSize="small" />
      {soonLabel}
    </Box>
  );
}
