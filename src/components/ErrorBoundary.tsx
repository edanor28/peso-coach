import React from 'react';
import { View, Text, Pressable, StyleSheet } from 'react-native';
import { Palette, Radii, Fonts } from '../theme/palette';

interface ErrorBoundaryProps {
  children: React.ReactNode;
}

interface ErrorBoundaryState {
  hasError: boolean;
  errorMessage: string;
}

export class ErrorBoundary extends React.Component<ErrorBoundaryProps, ErrorBoundaryState> {
  constructor(props: ErrorBoundaryProps) {
    super(props);
    this.state = { hasError: false, errorMessage: '' };
  }

  static getDerivedStateFromError(error: Error): ErrorBoundaryState {
    let readable = error.message || 'Ha ocurrido un error inesperado.';
    try {
      const parsed = JSON.parse(error.message);
      if (parsed && parsed.operationType) {
        readable = `Error de permisos o sincronización (${parsed.operationType}) en ${parsed.path || 'Firestore'}.`;
      }
    } catch {
      // Keep raw readable message
    }
    return { hasError: true, errorMessage: readable };
  }

  componentDidCatch(error: Error): void {
    console.error('[PesoCoach ErrorBoundary]', error);
  }

  handleReset = () => {
    this.setState({ hasError: false, errorMessage: '' });
  };

  render() {
    if (this.state.hasError) {
      return (
        <View style={styles.container}>
          <View style={styles.card}>
            <Text style={styles.kicker}>AVISO DE SISTEMA</Text>
            <Text style={styles.title}>Algo necesita tu atención</Text>
            <Text style={styles.body}>{this.state.errorMessage}</Text>
            <Pressable
              onPress={this.handleReset}
              style={({ pressed }) => [styles.button, pressed && styles.buttonPressed]}
            >
              <Text style={styles.buttonText}>Reintentar</Text>
            </Pressable>
          </View>
        </View>
      );
    }

    return this.props.children;
  }
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    minHeight: '100%' as unknown as number,
    backgroundColor: Palette.ink,
    alignItems: 'center',
    justifyContent: 'center',
    padding: 24,
  },
  card: {
    width: '100%',
    maxWidth: 420,
    backgroundColor: Palette.matte,
    borderRadius: Radii.xl,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    padding: 24,
    gap: 12,
  },
  kicker: {
    color: Palette.redText,
    fontSize: 11,
    fontWeight: '600',
    letterSpacing: 1.5,
  },
  title: {
    color: Palette.paper,
    fontSize: 28,
    fontFamily: Fonts.serifRegular,
  },
  body: {
    color: Palette.textSecondary,
    fontSize: 14,
    lineHeight: 20,
  },
  button: {
    marginTop: 8,
    minHeight: 48,
    borderRadius: Radii.md,
    backgroundColor: Palette.red,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 20,
  },
  buttonPressed: {
    opacity: 0.85,
  },
  buttonText: {
    color: Palette.paper,
    fontSize: 15,
    fontWeight: '600',
  },
});
