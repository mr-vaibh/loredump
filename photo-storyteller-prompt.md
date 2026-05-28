# AI Photo Storyteller — Flutter App Planning Prompt

Build a Flutter app (iOS + Android) that scans photos from the device gallery and generates dramatic, unhinged, deeply personal short-form stories for them — like a chaotic novelist got access to your camera roll.

## AI Stack

- Groq API for all story generation (fast inference, use a capable model like llama-3.3-70b or mixtral)
- Prompt engineering is critical — the default output should feel like gonzo fiction, not a photo caption

## Core Behavior

- Monitor the Camera album and auto-generate a story for every new photo that appears after the app is set up
- Group photos that are visually similar or taken close together in time into a story *series* (multi-part narrative, same arc)
- Default story tone: dramatic, unhinged, deeply cinematic — unreliable narrator, existential spirals, absurd stakes. "At this point I don't even know what I'm doing" is the baseline energy. Not wholesome, not generic, not cringe-inspirational
- Stories vary in length organically — a mundane photo gets 2 sentences of chaos, a good one gets a full scene

## Story Themes — User Selectable Per Photo or as Global Default

- **Dramatic / Unhinged** (default) — gonzo, cinematic, deeply personal chaos
- **Dark Comedy** — self-aware, dry, slightly nihilistic
- **Thriller / Noir** — everything is suspicious, everyone has a motive
- **Nature Documentary** — David Attenborough narrating your grocery run
- **Romance** — overwrought, telenovela energy
- **Cosmic Horror** — Lovecraftian dread about ordinary moments
- **Custom Prompt** — user writes their own system prompt / persona, applied to the photo

## Features

- **New photo auto-detection:** when app opens (or via background trigger if platform allows), detect new Camera photos and queue story generation
- **Backfill:** manual-only button — "Generate stories for all existing photos." Skips photos that already have a story. Shows progress. Does not run automatically ever
- **Re-generate:** any photo or series can have its story regenerated — pick a different theme or reroll same theme
- **Album picker:** user can pull any photo or entire album from gallery and generate stories on demand. Camera is the only auto-monitored album
- **Story library:** browse all stories linked to photos, filterable by theme, searchable by story text
- **Story detail view:** photo + full story, share as a styled image card

## Planning Deliverables

- Full app architecture — folder structure, state management choice, data flow
- Data model for photos, stories, series, themes
- Groq API integration plan — which model, how image data is passed (vision or description extraction?), rate limiting strategy
- Prompt design — the exact system prompt structure that produces the default dramatic tone, and how theme switching plugs in
- Photo similarity/grouping strategy — time proximity + perceptual hash or embedding, what threshold defines a series
- Screen-by-screen UX plan with navigation flow
- Phased build plan: MVP (Camera auto-scan + dramatic stories + library) → full feature set (themes, backfill, album picker, custom prompts, share cards)

Be concrete. Name the packages, name the screens, name the data models, name the Groq model. No hand-waving.
