Shader "Custom/SurfaceShader"
{   
    Properties 
    {
      _MainTex ("Base (RGB)", 2D) = "white" {}
      _ColorTint ("Tint", Color) = (1.0, 0.6, 0.6, 1.0)
    }
    SubShader {
      Tags { "RenderType" = "Opaque" "Queue"="Geometry+1" "ForceNoShadowCasting"="True" }
      LOD 200
      CGPROGRAM
      #pragma surface surf Standard finalcolor:mycolor
      #pragma vertex myvert
      #pragma multi_compile_fog

      uniform half4 unity_FogStart;
      uniform half4 unity_FogEnd;
      struct Input
      {
          float2 uv_MainTex;
          half fog;
      };
      fixed4 _ColorTint;

      void myvert (inout appdata_full v, out Input data)
      {
      UNITY_INITIALIZE_OUTPUT(Input,data);
      float pos = length(UnityObjectToViewPos(v.vertex).xyz);
      float diff = unity_FogEnd.x - unity_FogStart.x;
      float invDiff = 1.0f / diff;
      data.fog = clamp ((unity_FogEnd.x - pos) * invDiff, 0.0, 1.0);
      }
      sampler2D _MainTex;
      void mycolor (Input IN, SurfaceOutputStandard o, inout fixed4 color) 
      {
        #ifdef UNITY_PASS_FORWARDADD
            UNITY_APPLY_FOG_COLOR(IN.fog, color, float4(0,0,0,0));
        #else
            UNITY_APPLY_FOG_COLOR(IN.fog, color, unity_FogColor);
        #endif
      }
      void surf (Input IN, inout SurfaceOutputStandard o)
      {
         half4 c = tex2D (_MainTex, IN.uv_MainTex);
         o.Albedo = c.rgb;
         o.Alpha = c.a;
      }
      ENDCG
    } 
    Fallback "Diffuse"
  }