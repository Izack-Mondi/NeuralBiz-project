# Contributing to NeuralBiz

## Guidelines

- Extend the existing Flutter architecture rather than creating duplicate applications, screens, or navigation systems.
- Preserve existing backend integrations, models, queries, mutations, routes, and destination screens.
- Use reusable widgets for shared UI and keep unrelated modules unchanged.
- Do not hardcode production feed data. Mock data is permitted only for UI previews or AI opportunity content until the backend is available.
- Maintain the NeuralBiz dark visual language: deep charcoal backgrounds, green primary accents, accessible light typography, subtle borders, rounded corners, and restrained color usage.
- Ensure responsive layouts, safe-area support, loading and error states, touch feedback, and accessible contrast.
- Verify Flutter compilation and relevant tests after implementation.

## Navigation

The primary navigation destinations are exactly: Home, Network, Market, Opp, and Profile. Preserve the existing functionality of each destination.