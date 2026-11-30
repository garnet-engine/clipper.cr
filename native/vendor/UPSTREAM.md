# Clipper2 provenance

Source: https://github.com/AngusJohnson/Clipper2

Version: Clipper2_2.0.1
Commit: 21ebba05db8894f0c7217ad35ea518080f324946

`include/clipper2` and `src` are copied without changes from `CPP/Clipper2Lib` at that commit. `LICENSE` is the upstream Boost Software License 1.0. `../export.cpp` compiles the upstream C exports and adds exception containment for the three operations used by this wrapper. It contains no Garnet-specific geometry algorithms.
